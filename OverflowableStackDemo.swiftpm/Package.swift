// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import AppleProductTypes

let package = Package(
	name: "OverflowableStackDemo",
	platforms: [
		.iOS(.v18),
	],
	products: [
		.iOSApplication(
			name: "OverflowableStackDemo",
			targets: ["OverflowableStackDemo"],
			bundleIdentifier: "com.zumuya.OverflowableStackDemo",
			displayVersion: "1.0",
			bundleVersion: "1",
			appIcon: .placeholder(icon: .box),
			accentColor: .presetColor(.indigo),
			supportedDeviceFamilies: [
				.pad, .phone, .mac,
			],
			supportedInterfaceOrientations: [
				.portrait,
				.landscapeRight,
				.landscapeLeft,
				.portraitUpsideDown(.when(deviceFamilies: [.pad])),
			]
		),
	],
	dependencies: [
		.package(name: "OverflowableStack", path: "../"),
	],
	targets: [
		.executableTarget(
			name: "OverflowableStackDemo",
			dependencies: ["OverflowableStack"],
			path: "."
		),
	]
)