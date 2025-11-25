// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClarityTreeGrowth",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "ClarityTreeGrowth",
            targets: ["ClarityTreeGrowth"]
        ),
    ],
    dependencies: [
        // No external dependencies needed (TreeScene + TreeSceneView use only
        // SwiftUI + SpriteKit + Foundation/UIKit via SpriteKit).
    ],
    targets: [
        .target(
            name: "ClarityTreeGrowth",
            dependencies: [],
            resources: [
                .process("Resources")
            ]
        ),
    ]
)
