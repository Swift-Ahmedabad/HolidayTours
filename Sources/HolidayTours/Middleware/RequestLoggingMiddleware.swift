import Vapor

/// A custom *interceptor* middleware that logs every incoming request
/// and every outgoing response. This is a great place to add request
/// timing, request IDs, metrics, or tracing.
struct RequestLoggingMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        let start = DispatchTime.now()

        request.logger.info("→ \(request.method.rawValue) \(request.url.path)")

        // Hand control to the next responder in the chain (this is the "intercept").
        let response = try await next.respond(to: request)

        let nanos = DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds
        let millis = Double(nanos) / 1_000_000
        request.logger.info("← \(response.status.code) \(request.method.rawValue) \(request.url.path) (\(String(format: "%.1f", millis))ms)")

        return response
    }
}
