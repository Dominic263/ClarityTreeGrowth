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
        // We can add TCA later if needed
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture.git", branch: "main")
    ],
    targets: [
        .target(
            name: "ClarityTreeGrowth",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
            ],
            resources: [
                // This will allow us to include image assets
                .process("Resources")
            ]
        ),
    ]
)
