import Fluent
import Vapor

extension User: SessionAuthenticatable {
    var sessionID: UUID { self.id! }
}

// configure(_ app:): cookie-backed sessions (use .fluent to persist them).
app.sessions.use(.memory)
app.middleware.use(app.sessions.middleware)

// POST /login: verify credentials, then store the user in the session.
app.post("login") { req async throws -> HTTPStatus in
    let credentials = try req.content.decode(Credentials.self)
    guard let user = try await User.query(on: req.db)
        .filter(\.$email == credentials.email)
        .first(),
          try Bcrypt.verify(credentials.password, created: user.passwordHash)
    else { throw Abort(.unauthorized) }

    req.session.authenticate(user)
    return .ok
}

// Load the user from the session on every request.
struct UserSessionAuthenticator: AsyncSessionAuthenticator {
    typealias User = User

    func authenticate(sessionID: UUID, for request: Request) async throws {
        if let user = try await User.find(sessionID, on: request.db) {
            request.auth.login(user)
        }
    }
}

// Protect routes with the session authenticator.
let protected = app.grouped(UserSessionAuthenticator(), User.guardMiddleware())

// POST /logout
app.post("logout") { req -> HTTPStatus in
    req.session.destroy()
    return .noContent
}
