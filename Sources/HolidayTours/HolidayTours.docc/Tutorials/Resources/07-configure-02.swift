import Fluent
import FluentSQLiteDriver
import Leaf
import Vapor

public func configure(_ app: Application) async throws {
    // Renders `.leaf` templates from `Resources/Views/` (falling back to the package root when launched from Xcode DerivedData).
    if !FileManager.default.fileExists(atPath: app.directory.viewsDirectory) {
        let packageViews = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Resources/Views/")
            .path
        if FileManager.default.fileExists(atPath: packageViews) {
            app.directory.viewsDirectory = packageViews
        }
    }
    app.views.use(.leaf)

    app.middleware.use(RequestLoggingMiddleware(), at: .beginning)
    app.middleware.use(CORSMiddleware(configuration: .init(
        allowedOrigin: .all,
        allowedMethods: [.GET, .POST, .PUT, .OPTIONS, .DELETE, .PATCH],
        allowedHeaders: [.accept, .authorization, .contentType, .origin, .xRequestedWith]
    )))

    let databasePath = Environment.get("DATABASE_PATH") ?? "holiday-tours.sqlite"
    app.databases.use(.sqlite(.file(databasePath)), as: .sqlite)

    app.migrations.add(CreateCountry())
    app.migrations.add(CreateHolidayDestination())
    app.migrations.add(CreateTour())
    app.migrations.add(SeedData())
    try await app.autoMigrate()

    try routes(app)
}
