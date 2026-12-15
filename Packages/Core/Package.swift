// swift-tools-version: 6.0

import PackageDescription

// Shared code used by every feature package. Never depends on a feature.
let package = Package(
    name: "Core",
    platforms: [.iOS(.v18), .macOS(.v15), .visionOS(.v2)],
    products: [
        .library(name: "Networking", targets: ["Networking"]),
    ],
    targets: [
        .target(name: "Networking"),
        .testTarget(name: "NetworkingTests", dependencies: ["Networking"]),
    ]
)
