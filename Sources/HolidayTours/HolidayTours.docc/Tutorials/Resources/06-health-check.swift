import Fluent
import Vapor

struct HealthResponse: Content {
    let status: String
    let database: String
}

// GET /health: 200 when the process AND the database are ready,
// 503 when the database can't answer. Deploy platforms poll this.
app.get("health") { req async throws -> HealthResponse in
    do {
        _ = try await Country.query(on: req.db).count()
        return HealthResponse(status: "ok", database: "up")
    } catch {
        req.logger.error("Health check failed: \(error)")
        throw Abort(.serviceUnavailable, reason: "Database unavailable")
    }
}
