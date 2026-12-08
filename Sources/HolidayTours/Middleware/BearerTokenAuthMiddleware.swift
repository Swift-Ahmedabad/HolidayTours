import Vapor

/// A minimal *auth* interceptor that requires a shared bearer token.
///
/// Requests must include an `Authorization: Bearer <token>` header matching
/// the `API_TOKEN` environment variable, otherwise the request is rejected
/// with `401 Unauthorized` before it reaches your route handler.
struct BearerTokenAuthMiddleware: AsyncMiddleware {
    let token: String

    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        guard let authorization = request.headers.bearerAuthorization else {
            throw Abort(.unauthorized, reason: "Missing bearer token.")
        }
        guard authorization.token == token else {
            throw Abort(.unauthorized, reason: "Invalid bearer token.")
        }
        // Authorized: continue down the middleware chain to the route.
        return try await next.respond(to: request)
    }
}
