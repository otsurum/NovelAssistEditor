// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AppFeature",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "AppFeature",
            targets: ["AppFeature", "Extension", "WorkListFeature", "WorkDetailFeature", "CharacterDetailFeature", "CharacterCardListFeature", "StoryListFeature", "TextEditorFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../AppCore"),
        .package(path: "../Persistance"),
        .package(path: "../VerticalTextKit"),
        // Xcode 27 / Swift 6.4 対応は TCA 1.26.0 以降。1.26.2 以降は IssueReporting の依存先が
        // swift-issue-reporting へ改名されており、PointFree 製パッケージを同世代で揃える必要がある。
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.26.2"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Extension"
        ),
        .target(
            name: "AppFeature",
            dependencies: [
                "AppCore",
                "WorkListFeature",
                "WorkDetailFeature",
            ]
        ),
        .target(
            name: "WorkListFeature",
            dependencies: [
                "AppCore",
                "Extension",
                "CharacterCardListFeature",
                "StoryListFeature",
                "Persistance",
                "WorkDetailFeature",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "WorkDetailFeature",
            dependencies: [
                "AppCore",
                "Extension",
                "Persistance",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "CharacterDetailFeature",
            dependencies: [
                "AppCore",
                "Extension",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "CharacterCardListFeature",
            dependencies: [
                "AppCore",
                "Extension",
                "CharacterDetailFeature",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "StoryListFeature",
            dependencies: [
                "AppCore",
                "Extension",
                "TextEditorFeature",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "TextEditorFeature",
            dependencies: [
                "AppCore",
                "Extension",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "VerticalTextInput", package: "VerticalTextKit"),
                .product(name: "VerticalTextCanvas", package: "VerticalTextKit"),
            ]
        ),
        .testTarget(
            name: "WorkListFeatureTests",
            dependencies: [
                "AppCore",
                "Persistance",
                "WorkDetailFeature",
                "WorkListFeature",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .testTarget(
            name: "WorkDetailFeatureTests",
            dependencies: [
                "AppCore",
                "Persistance",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "WorkDetailFeature",
            ]
        ),
        .testTarget(
            name: "AppFeatureTests",
            dependencies: ["AppFeature"]
        ),
    ]
)
