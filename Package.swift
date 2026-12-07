// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Agora",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Agora", targets: ["Agora"])
    ],
    targets: [
        .executableTarget(
            name: "Agora",
            path: "Sources/Agora"
        ),
        .testTarget(
            name: "AgoraTests",
            dependencies: ["Agora"],
            path: "Tests/AgoraTests"
        )
    ]
)
