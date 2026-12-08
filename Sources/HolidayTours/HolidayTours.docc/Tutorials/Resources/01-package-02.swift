// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "HolidayTours",
    platforms: [.macOS(.v13)],
    dependencies: [
        // 💧 Vapor: server-side Swift web framework.
        .package(url: "https://github.com/vapor/vapor.git", from: "4.99.3"),
    ],
    targets: [
        .executableTarget(
            name: "HolidayTours",
            dependencies: [
                .product(name: "Vapor", package: "vapor"),
            ]
        )
    ]
)
