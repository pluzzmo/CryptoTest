// swift-tools-version: 6.0

import PackageDescription

// One feature = one module. Its clean-architecture layers are folders (Domain/, Data/, Presentation/):
// Presentation -> Domain <- Data -> Networking (Core). Features never import each other.
let package = Package(
    name: "CryptoFeatureFeature",
    platforms: [.iOS(.v18), .macOS(.v15), .visionOS(.v2)],
    products: [
        .library(name: "CryptoFeatureFeature", targets: ["CryptoFeatureFeature"]),
    ],
    dependencies: [
        .package(path: "../Core"),
    ],
    targets: [
        .target(
            name: "CryptoFeatureFeature",
            dependencies: [.product(name: "Networking", package: "Core")]
        ),
        .testTarget(name: "CryptoFeatureFeatureTests", dependencies: ["CryptoFeatureFeature"]),
    ]
)
