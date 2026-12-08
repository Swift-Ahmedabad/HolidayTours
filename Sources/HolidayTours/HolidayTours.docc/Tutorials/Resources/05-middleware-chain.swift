import Vapor

// A middleware is an interceptor: it sees the request on the way in,
// can short-circuit, calls the rest of the chain, and sees the response.
struct ExampleMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        // 1. Before: inspect or modify the request (or throw to stop here).
        request.logger.info("→ \(request.method.rawValue) \(request.url.path)")

        // 2. Call the next responder: another middleware or the route handler.
        let response = try await next.respond(to: request)

        // 3. After: inspect or modify the response.
        response.headers.replaceOrAdd(name: "X-Powered-By", value: "Vapor")
        return response
    }
}

// Global: wraps every route. `.beginning` makes it the outermost layer.
app.middleware.use(ExampleMiddleware(), at: .beginning)

// Scoped: only the routes registered on this group get it.
let protected = app.grouped(ExampleMiddleware())
protected.get("tours", use: tours.index)
