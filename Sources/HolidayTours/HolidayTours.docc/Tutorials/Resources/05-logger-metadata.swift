import Vapor

// In `configure(_ app:)`: label every log line with app-wide metadata.
app.logger[metadataKey: "app"] = "HolidayTours"
app.logger.logLevel = .info

// Per-request loggers already carry Vapor's `request-id` metadata, and you can
// add your own. In a route handler:
app.get("hello") { req in
    req.logger.info("Saying hello", metadata: ["route": "GET /hello"])
    return "Hello, world!"
}

// Read metadata back with a key:
//     req.logger[metadataKey: "request-id"]
