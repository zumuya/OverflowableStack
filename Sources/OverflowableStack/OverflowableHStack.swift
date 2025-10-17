/**
 # OverflowableStack: OverflowableHStack.swift
 
 Copyright © 2025 zumuya
 
 Permission is hereby granted, free of charge, to any person obtaining a copy of this software
 and associated documentation files (the "Software"), to deal in the Software without restriction,
 including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense,
 and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do
 so, subject to the following conditions:
 The above copyright notice and this permission notice shall be included in all copies or substantial
 portions of the Software.
 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
 INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR
 APARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
 COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
 AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
 WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
**/

import SwiftUI

public struct OverflowableHStack<Content: View>: View
{
	public var alignment: VerticalAlignment
	public var spacing: Double
	public var centralizes: Bool
	public var content: Content
	
	public init(alignment: VerticalAlignment = .center, spacing: Double = 10.0, centralizes: Bool = true, @ViewBuilder content: @escaping () -> Content)
	{
		self.alignment = alignment
		self.spacing = spacing
		self.centralizes = centralizes
		self.content = content()
		self.visibleViewCount = visibleViewCount
		self.proposedMenuButtonWidth = proposedMenuButtonWidth
	}
	
	@State private var visibleViewCount = 0
	@State private var proposedMenuButtonWidth: Double?
	
	public var body: some View
	{
		func makeCollapsedMenu<V: View>(@ViewBuilder content: () -> V) -> some View
		{
			Menu {
				content()
			} label: {
				Label("Collapsed", systemImage: "chevron.forward.2")
					.labelStyle(.iconOnly)
			}
			.menuIndicator(.hidden)
			.fixedSize()
		}
		
		return HStack(alignment: alignment, spacing: spacing) {
			Group(subviews: content) { subviewsCollection in
				Layout(spacing: spacing, reservedMenuButtonWidth: (proposedMenuButtonWidth ?? 0), centralizes: centralizes) {
					ForEach(subviewsCollection) { subview in
						ViewThatFits(in: .horizontal) {
							subview
								.existencePreference()
								.transition(.identity)
							
							Color.clear
								.frame(width: 0, height: 0)
								.frame(maxHeight: .infinity)
								.existencePreference(0)
								.accessibilityHidden(true)
								.transition(.identity)
						}
						.transition(.asymmetric(insertion: .identity, removal: .scale))
					}
				}
				.onPreferenceChange(ExistencePreferenceKey.self) { count in
					visibleViewCount = count
				}
				.overlay {
					GeometryReader { geometryProxy in
						ZStack {
							makeCollapsedMenu { Text("") }
								.hidden()
								.accessibilityHidden(true)
								.widthPreference()
								.onPreferenceChange(WidthPreferenceKey.self) { width in
									proposedMenuButtonWidth = width
								}
							
							if visibleViewCount < subviewsCollection.count {
								makeCollapsedMenu {
									Group(subviews: content) { subviewsCollection in
										ForEach(subviewsCollection[visibleViewCount..<subviewsCollection.count]) { subview in
											subview
										}
									}
								}
								.pickerStyle(.inline)
								.transition(.identity)
							}
						}
						.frame(width: geometryProxy.size.width, height: geometryProxy.size.height, alignment: .trailing)
					}
				}
			}
		}
	}
	
	private struct Layout: SwiftUI.Layout
	{
		var spacing: Double
		var reservedMenuButtonWidth: Double
		var centralizes: Bool
		
		//MARK: - Cache
		
		struct Cache
		{
			var sizes: [CGSize]
		}
		func makeCache(subviews: Subviews) -> Cache
		{
			.init(sizes: subviews.map { $0.sizeThatFits(.unspecified) })
		}
		func updateCache(_ cache: inout Cache, subviews: Subviews)
		{
			cache = makeCache(subviews: subviews)
		}
		
		//MARK: - Layout
		
		func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize
		{
			guard (cache.sizes.count == subviews.count) else { return .zero }
			
			var visibleCount = cache.sizes.count
			var totalWidth = cache.sizes.reduce(0.0) { $0 + $1.width } + (spacing * .init(cache.sizes.count - 1))
			for i in 0..<cache.sizes.count {
				var endLoop = false
				let viewIndex = subviews.indices.reversed()[i]
				let size = cache.sizes[viewIndex]
				switch i {
				case 1:
					totalWidth += (spacing + reservedMenuButtonWidth)
					fallthrough
				case 0, 2..<(cache.sizes.count - 1):
					if (totalWidth <= (proposal.width ?? .infinity)) {
						endLoop = true
					} else {
						totalWidth -= (spacing + size.width)
						visibleCount -= 1
					}
				case (cache.sizes.count - 1):
					totalWidth = (size.width + spacing + reservedMenuButtonWidth)
				default:
					fatalError()
				}
				if endLoop {
					break
				}
			}
			let maxHeight = cache.sizes.max(by: { $0.height < $1.height })?.height ?? 0.0
			if (visibleCount == 1), (visibleCount != cache.sizes.count), let proposalWidth = proposal.width {
				return .init(width: max(totalWidth, proposalWidth), height: maxHeight)
			} else {
				return .init(width: (proposal.width ?? totalWidth), height: maxHeight)
			}
		}
		
		func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache)
		{
			guard (cache.sizes.count == subviews.count) else { return }
			
			var visibleViewIndexes = IndexSet()
			var totalWidth = 0.0
			do {
				for i in 0..<subviews.count {
					let viewIndex = i
					let size = cache.sizes[viewIndex]
					
					let limitedWidth: Double = switch i {
					case (subviews.count - 1):
						bounds.size.width
					default:
						(bounds.size.width - spacing - reservedMenuButtonWidth)
					}
					if (i == 0) || ((totalWidth + spacing + size.width) <= limitedWidth) {
						visibleViewIndexes.insert(viewIndex)
						totalWidth += ((i == 0) ? size.width : (spacing + size.width))
					} else {
						break
					}
				}
			}
			var x: Double = if centralizes, let proposalWidth = proposal.width {
				if (visibleViewIndexes.count == cache.sizes.count) {
					((proposalWidth - totalWidth) * 0.5)
				} else {
					max(0.0, min(((proposalWidth - totalWidth) * 0.5), (proposalWidth - totalWidth - spacing - reservedMenuButtonWidth)))
				}
			} else {
				0.0
			}
			for (viewIndex, subview) in subviews.enumerated() {
				let size = cache.sizes[viewIndex]
				if visibleViewIndexes.contains(viewIndex) {
					subview.place(
						at: CGPoint(x: (bounds.origin.x + x), y: bounds.midY),
						anchor: .leading,
						proposal: ProposedViewSize(width: size.width, height: size.height)
					)
					x += (size.width + spacing)
				} else {
					subview.place(
						at: CGPoint(x: (bounds.origin.x + x), y: bounds.midY),
						anchor: .leading,
						proposal: ProposedViewSize(width: 0.0, height: size.height)
					)
				}
			}
		}
	}
}
private struct ExistencePreferenceKey: PreferenceKey
{
	typealias Value = Int
	static let defaultValue = 0
	
	static func reduce(value: inout Int, nextValue: () -> Int)
	{
		value += nextValue()
	}
}
private struct WidthPreferenceKey: PreferenceKey
{
	typealias Value = Double?
	static let defaultValue: Double? = nil
	
	static func reduce(value: inout Double?, nextValue: () -> Double?)
	{
		value = nextValue()
	}
}
private extension View
{
	func existencePreference(_ value: Int = 1) -> some View
	{
		preference(key: ExistencePreferenceKey.self, value: value)
	}
	func widthPreference() -> some View
	{
		overlay {
			GeometryReader { geometry in
				Spacer()
					.preference(key: WidthPreferenceKey.self, value: geometry.size.width)
			}
		}
	}
}
