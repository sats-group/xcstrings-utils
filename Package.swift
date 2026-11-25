// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "XcstringUtils",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "xcstring-utils", targets: ["xcstring-utils"]),
        .library(name: "XcstringUtilsCore", targets: ["XcstringUtilsCore"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "xcstring-utils",
            dependencies: [
                "XcstringUtilsCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
        ),
        .target(name: "XcstringUtilsCore"),
        .testTarget(name: "XcstringUtilsCoreTests", dependencies: ["XcstringUtilsCore"]),
    ],
)
