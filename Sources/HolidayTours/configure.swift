import Fluent
import FluentSQLiteDriver
import Vapor

public func configure(_ app: Application) async throws {
    // MARK: - Middleware (intercepts)

    // Order matters: middleware listed first runs first on the way in,
    // and last on the way out. Our logger should wrap everything else.
    app.middleware.use(RequestLoggingMiddleware(), at: .beginning)

    // Vapor ships built-in middleware. CORS is a good example of an interceptor.
    let cors = CORSMiddleware(configuration: .init(
        allowedOrigin: .all,
        allowedMethods: [.GET, .POST, .PUT, .OPTIONS, .DELETE, .PATCH],
        allowedHeaders: [.accept, .authorization, .contentType, .origin, .xRequestedWith]
    ))
    app.middleware.use(cors)

    // MARK: - Database (SQLite via Fluent)

    let databasePath = Environment.get("DATABASE_PATH") ?? "holiday-tours.sqlite"
    app.databases.use(.sqlite(.file(databasePath)), as: .sqlite)

    // MARK: - Migrations

    app.migrations.add(CreateCountry())
    app.migrations.add(CreateHolidayDestination())
    app.migrations.add(CreateTour())
    app.migrations.add(SeedData())

    // Bring the schema up to date and seed example data.
    try await app.autoMigrate()

    // MARK: - Routes

    try routes(app)
}
