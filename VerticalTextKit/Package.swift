// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "VerticalTextKit",
    defaultLocalization: "ja",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        // VerticalTextInput: NSTextView ベースの縦書き入力コンポーネント。SwiftUI/AppKit 以外に依存しない。
        .library(
            name: "VerticalTextInput",
            targets: ["VerticalTextInput"]
        ),
        // VerticalTextCanvas: 原稿用紙風の執筆エリア（ルーラー・ステータスバー含む）。VerticalTextInput に依存する。
        .library(
            name: "VerticalTextCanvas",
            targets: ["VerticalTextCanvas"]
        ),
    ],
    targets: [
        .target(
            name: "VerticalTextInput"
        ),
        .target(
            name: "VerticalTextCanvas",
            dependencies: [
                "VerticalTextInput",
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "VerticalTextInputTests",
            dependencies: ["VerticalTextInput"]
        ),
        .testTarget(
            name: "VerticalTextCanvasTests",
            dependencies: ["VerticalTextCanvas"]
        ),
    ]
)
