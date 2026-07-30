// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "SecondBrain",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "SecondBrain", targets: ["SecondBrain"])],
    targets: [
        .executableTarget(name: "SecondBrain", path: "Sources/SecondBrain"),
        .testTarget(
            name: "SecondBrainTests",
            dependencies: ["SecondBrain"],
            path: "Tests/SecondBrainTests"
        )
    ]
)
