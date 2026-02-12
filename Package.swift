// swift-tools-version: 6.2

import CompilerPluginSupport
import PackageDescription

let package = Package(
	name: "swift-lexing",
	platforms: [
		.macOS(.v26),
		.iOS(.v26),
		.tvOS(.v26),
		.watchOS(.v26),
		.macCatalyst(.v26),
		.visionOS(.v26),
	],
	products: [
		.library(name: "Lexing", targets: ["Lexing"]),
	],
	traits: [
		.trait(name: "StateMachineCodegen"),
	],
	dependencies: [
		.package(url: "https://github.com/swiftlang/swift-syntax.git", from: "602.0.0"),
		.package(url: "https://github.com/apple/swift-collections.git", from: "1.0.5"),
		.package(url: "https://github.com/apple/swift-algorithms.git", from: "1.2.0"),
		.package(url: "https://github.com/swiftlang/swift-experimental-string-processing.git", revision: "swift-6.1.1-RELEASE"),
		.package(url: "https://github.com/stackotter/swift-macro-toolkit.git", from: "0.8.0"),
		.package(url: "https://github.com/apple/swift-docc-plugin.git", from: "1.3.0"),
		.package(url: "https://github.com/pointfreeco/swift-macro-testing.git", from: "0.6.4"),
		.package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.12.0"),
		.package(url: "https://github.com/pointfreeco/swift-custom-dump.git", from: "1.3.4"),
	],
	targets: [
		.target(name: "GraphExportSupport"),
		.target(name: "RegexSupport", dependencies: [
			.product(name: "_RegexParser", package: "swift-experimental-string-processing"),
			"GraphExportSupport",
		]),
		.macro(
			name: "LexerMacros",
			dependencies: [
				.product(name: "SwiftSyntax", package: "swift-syntax"),
				.product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
				.product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
				.product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
				.product(name: "OrderedCollections", package: "swift-collections"),
				.product(name: "Algorithms", package: "swift-algorithms"),
				.product(name: "_RegexParser", package: "swift-experimental-string-processing"),
				.product(name: "MacroToolkit", package: "swift-macro-toolkit"),
				"RegexSupport",
			], swiftSettings: [
				.enableExperimentalFeature("Lifetimes"),
				.enableExperimentalFeature("InoutLifetimeDependence"),
			]),
		.target(name: "Lexing", dependencies: ["LexerMacros"]),
		.testTarget(name: "RegexTests", dependencies: [
			.product(name: "CustomDump", package: "swift-custom-dump"),
			"RegexSupport",
			"LexerMacros",
		]),
		.testTarget(
			name: "LexerTests",
			dependencies: [
				.product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
				.product(name: "MacroTesting", package: "swift-macro-testing"),
				.product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
				.product(name: "CustomDump", package: "swift-custom-dump"),
				"LexerMacros",
				"Lexing",
			],
			resources: [
				.copy("__Snapshots__"),
			]
		),
	]
)
