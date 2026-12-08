import Vapor

// A request-id interceptor: tag logs and echo the id back to the client.
struct RequestIDMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        let id = request.headers.first(name: "X-Request-ID") ?? UUID().uuidString
        request.logger[metadataKey: "request-id"] = "\(id)"

        let response = try await next.respond(to: request)
        response.headers.replaceOrAdd(name: "X-Request-ID", value: id)
        return response
    }
}

// Register before other middleware on the way in.
app.middleware.use(RequestIDMiddleware(), at: .beginning)

// Lifecycle hooks run at boot and shutdown.
struct StartupLogger: LifecycleHandler {
    func didBoot(_ app: Application) throws {
        app.logger.info("HolidayTours is ready")
    }

    func shutdown(_ app: Application) {
        app.logger.info("HolidayTours is shutting down")
    }
}
app.lifecycle.use(StartupLogger())

// More interceptors to add: rate limiting, security headers, metrics,
// error mapping, compression.
