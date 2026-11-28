// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "fertility",
    platforms: [.iOS(.v17)],
    products: [
        .executable(name: "fertility", targets: ["fertility"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "fertility",
            dependencies: [],
            path: "Sources"
        )
    ]
)