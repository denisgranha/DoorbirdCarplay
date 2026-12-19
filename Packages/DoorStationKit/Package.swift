// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DoorStationKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DoorStationKit", targets: ["DoorStationKit"]),
    ],
    targets: [
        .target(name: "DoorStationKit", resources: [.process("Resources")]),
        .testTarget(name: "DoorStationKitTests", dependencies: ["DoorStationKit"]),
    ]
)
