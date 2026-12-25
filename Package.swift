// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "rumble",
    platforms: [
        .macOS(.v12), .iOS(.v15)
    ],
    products: [
        .library(name: "rumble", targets: ["rumble"]),
    ],
    targets: [
        .target(
            name: "rumble",
            path: "src"
        ),
    ]
)