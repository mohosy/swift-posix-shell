// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "swift-posix-shell",
    products: [
        .executable(name: "swift-posix-shell", targets: ["swift-posix-shell"])
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "swift-posix-shell"
        ),
        .testTarget(
            name: "swift-posix-shellTests",
            dependencies: ["swift-posix-shell"]
        ),
    ]
)
