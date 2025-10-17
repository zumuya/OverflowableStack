// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
	name: "OverflowableStack",
	platforms: [
		.iOS(.v18),
		.macOS(.v15),
	],
	products: [
		.library(
			name: "OverflowableStack",
			targets: ["OverflowableStack"]
		),
	],
	targets: [
		.target(
			name: "OverflowableStack"
		),
	]
)
