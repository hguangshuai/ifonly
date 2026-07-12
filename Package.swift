// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IfOnlyCore",
    platforms: [.macOS(.v13)],
    products: [.library(name: "IfOnlyCore", targets: ["IfOnlyCore"])],
    targets: [
        .target(name: "IfOnlyCore", path: "App/Sources/Core"),
        .testTarget(name: "IfOnlyCoreTests", dependencies: ["IfOnlyCore"], path: "CrossPlatformTests")
    ]
)

