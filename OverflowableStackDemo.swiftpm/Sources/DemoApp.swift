import SwiftUI
import OverflowableStack

@main struct DemoApp: App
{
	@State private var selection = "apple"
	@State private var centralizes = true
	@State private var menuC = 2
	
	var body: some Scene
	{
		Window("Main", id: "main") {
			Color.clear
			.scenePadding()
			.toolbar {
				ToolbarItem(placement: .accessoryBar(id: "aaa")) {
					OverflowableHStack(spacing: 2, centralizes: centralizes) {
						Menu("Options") {
							Section {
								Button("Reload Items", systemImage: "arrow.trianglehead.2.clockwise") {
									menuC = ((menuC + 1) % 4)
								}
							}
							Section {
								Picker("Position", selection: $centralizes) {
									Group {
										Label("Leading", systemImage: "arrow.backward.to.line").tag(false)
										Label("Center", systemImage: "arrow.right.and.line.vertical.and.arrow.left").tag(true)
									}
								}
								.pickerStyle(.inline)
							}
						}
						ForEach(0..<menuC, id: \.self) {
							Button("Item \($0 + 1)") { }
						}
						Picker("Fruit", selection: $selection) {
							Text("Apple").tag("apple")
							Text("Orange").tag("orange")
							Text("Banana").tag("banana")
						}
					}
				}
			}
		}
	}
}
