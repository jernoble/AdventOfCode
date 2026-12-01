// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "main",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(name: "part1", targets: ["part1"]),
        .executable(name: "part2", targets: ["part2"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-collections", from: "1.1.0"),
    ],
    targets: [
        .executableTarget(name: "part1", dependencies: [
            .product(name: "Collections", package: "swift-collections"),
        ]),
        .executableTarget(name: "part2", dependencies: [
            .product(name: "Collections", package: "swift-collections"),
        ]),
    ]
)
