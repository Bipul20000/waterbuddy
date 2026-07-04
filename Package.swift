// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WaterBuddy",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "WaterBuddy",
            path: "Sources/WaterBuddy",
            resources: [.process("Resources")]
        )
    ]
)
