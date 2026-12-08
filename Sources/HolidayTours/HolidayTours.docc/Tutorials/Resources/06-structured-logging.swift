import Logging
import Vapor

// App-wide metadata: every line from this process is labeled.
app.logger[metadataKey: "app"] = "HolidayTours"

// LOG_LEVEL=trace|debug|info|notice|warning|error|critical
app.logger.logLevel = Environment.get("LOG_LEVEL").flatMap { Logger.Level(rawValue: $0) } ?? .info

// In a handler or middleware: request-scoped fields.
req.logger[metadataKey: "route"] = "\(req.method.rawValue) \(req.url.path)"
req.logger.info("Creating tour", metadata: [
    "destination_id": .string(destinationID.uuidString),
    "user_id": .string(userID.uuidString),
])

// Errors carry their own context.
do {
    try await tour.save(on: req.db)
} catch {
    req.logger.error("Failed to save tour", metadata: [
        "error": .string(String(describing: error)),
    ])
    throw error
}

// Fluent logs every SQL statement at .debug, so LOG_LEVEL=debug shows the SQL.
// In production, keep .info and plug in a JSON log handler.
