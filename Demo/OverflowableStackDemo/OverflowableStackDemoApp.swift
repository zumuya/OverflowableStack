/**
 # OverflowableStack: OverflowableStackDemoApp.swift
 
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
import OverflowableStack

@main struct DemoApp: App
{
	@State private var selection = "apple"
	@State private var centralizes = true
	@State private var itemsCount = 2
	
	enum Item: String, CaseIterable
	{
		case 吾輩は猫である, 坊つちやん, 草枕, 三四郎, それから
		case 門, 彼岸過迄, 行人, こゝろ, 道草, 明暗
	}
	
	var body: some Scene
	{
		Window("Demo", id: "main") {
			Color.clear
			.scenePadding()
			.toolbar {
				ToolbarItemGroup(placement: .principal) {
					Button("Remove Items", systemImage: "minus") {
						itemsCount = max(0, (itemsCount - 1))
					}
					.buttonRepeatBehavior(.enabled)
					.disabled(itemsCount == 0)
					
					Button("Add Items", systemImage: "plus") {
						itemsCount = min(Item.allCases.count, (itemsCount + 1))
					}
					.buttonRepeatBehavior(.enabled)
					.disabled(itemsCount == Item.allCases.count)
				}
				ToolbarItem(placement: .principal) {
					Picker("Alignment", selection: $centralizes) {
						Label("Leading", systemImage: "arrow.backward.to.line").tag(false)
						Label("Center", systemImage: "arrow.right.and.line.vertical.and.arrow.left").tag(true)
					}
					.pickerStyle(.segmented)
				}
				ToolbarItem(placement: .accessoryBar(id: "favorites")) {
					OverflowableHStack(spacing: 2, centralizes: centralizes) {
						ForEach(Item.allCases[0..<itemsCount], id: \.self) {
							Button($0.rawValue) { }
						}
						Picker("Fruit", selection: $selection) {
							Text("Apple").tag("apple")
							Text("Orange").tag("orange")
							Text("Banana").tag("banana")
						}
					}
					.animation(.smooth(duration: 0.16), value: itemsCount)
				}
			}
		}
		.windowToolbarStyle(.unifiedCompact(showsTitle: false))
	}
}
