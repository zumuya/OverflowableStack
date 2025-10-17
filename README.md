# OverflowableStack

SwiftUI view for accessory bar on macOS

- Requirements: macOS 15 or later

## Basic Usage

`OverflowableHStack` is Similar to `HStack`, but it groups overflowing views into a menu.

![Demo](README_demo.gif)

```swift
import SwiftUI
import OverflowableStack

@main struct MyApp: App {
    @State private var selection = "apple"
    
    var body: some Scene {
        Window("Main", id: "main") {
            Color.clear
                .toolbar {
                    ToolbarItem(placement: .accessoryBar(id: "favorites")) {
                        OverflowableHStack(spacing: 2) {
                            ForEach(0..<5, id: \.self) {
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

```

## License

This library is distributed under the terms of the [MIT License](LICENSE).
