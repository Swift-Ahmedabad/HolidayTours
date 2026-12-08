import Fluent
import FluentSQLiteDriver
import Vapor

public func configure(_ app: Application) async throws {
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
