// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

var pDependencies = [PackageDescription.Package.Dependency]()
var tDependencies = [PackageDescription.Target.Dependency]()

pDependencies += [
    .package(url: "https://github.com/zhtut/logging-kit.git", from: "0.1.0"),
    //            .package(path: "../../logging-kit"),
]

tDependencies += [
    .product(name: "LoggingKit", package: "logging-kit"),
]
#if os(macOS) || os(iOS)
// ios 和 macos不需要这个，系统自带了
#else
let latestVersion: Range<Version> = "0.0.1"..<"99.99.99"
pDependencies += [
    .package(url: "https://github.com/zhtut/CombineX.git", latestVersion),
]
tDependencies += [
    "CombineX",
]
#endif

let package = Package(
    name: "URLWebSocket",
    platforms: [
        .macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9) // 支持 Swift 6.0 的最低版本
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "URLWebSocket",
            targets: ["URLWebSocket"]
        ),
    ],
    dependencies: pDependencies,
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "URLWebSocket",
            dependencies: tDependencies
        ),
        .testTarget(
            name: "URLWebSocketTests",
            dependencies: ["URLWebSocket"]
        ),
    ]
)
