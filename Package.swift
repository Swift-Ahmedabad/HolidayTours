// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "HolidayTours",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        // 💧 Vapor: server-side Swift web framework.
        .package(url: "https://github.com/vapor/vapor.git", from: "4.99.3"),
        // 🗄️ Fluent: ORM + migrations.
        .package(url: "https://github.com/vapor/fluent.git", from: "4.9.0"),
        // 🪶 FluentSQLiteDriver: SQLite backend for Fluent.
        .package(url: "https://github.com/vapor/fluent-sqlite-driver.git", from: "4.6.0"),
        // 📚 Swift-DocC plugin: build documentation with `swift package generate-documentation`.
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.4.0"),
        // 🍃 Leaf: server-side HTML templating engine for Vapor.
        .package(url: "https://github.com/vapor/leaf.git", from: "4.3.0"),
    ],
    targets: [
        .executableTarget(
            name: "HolidayTours",
            dependencies: [
                .product(name: "Vapor", package: "vapor"),
                .product(name: "Fluent", package: "fluent"),
                .product(name: "FluentSQLiteDriver", package: "fluent-sqlite-driver"),
                .product(name: "Leaf", package: "leaf"),
            ]
        ),
        .testTarget(
            name: "HolidayToursTests",
            dependencies: [
                .target(name: "HolidayTours"),
                .product(name: "XCTVapor", package: "vapor"),
            ]
        ),
    ]
)
