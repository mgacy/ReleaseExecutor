// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ReleaseExecutor",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "ReleaseExecutor", targets: ["ReleaseExecutor"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-log.git", from: "1.5.3"),
        .package(url: "https://github.com/apple/swift-tools-support-core.git", .upToNextMinor(from: "0.6.1")),
        .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.19.0"),
        .package(url: "https://github.com/swiftlang/swift-subprocess.git", from: "0.2.1")
    ],
    targets: [
        .target(
            name: "ReleaseExecutor",
            dependencies: [
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
                .product(name: "Logging", package: "swift-log"),
                .product(name: "Subprocess", package: "swift-subprocess"),
                .product(name: "SwiftToolsSupport-auto", package: "swift-tools-support-core")
            ]
        ),
        .testTarget(
            name: "ReleaseExecutorTests",
            dependencies: ["ReleaseExecutor"]
        ),
    ]
)
