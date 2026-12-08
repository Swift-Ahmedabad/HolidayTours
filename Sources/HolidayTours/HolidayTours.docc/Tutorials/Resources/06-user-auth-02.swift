import Fluent
import Vapor

final class User: Model, Content, Authenticatable {
    static let schema = "users"

    @ID(key: .id) var id: UUID?
    @Field(key: "email") var email: String
    @Field(key: "password_hash") var passwordHash: String

    init() {}
}

// Never store the plain password.
let user = User()
user.email = payload.email
user.passwordHash = try Bcrypt.hash(payload.password)
try await user.create(on: req.db)

// HTTP Basic: validate email + password.
struct UserAuthenticator: AsyncBasicAuthenticator {
    func authenticate(basic: BasicAuthorization, for request: Request) async throws {
        guard let user = try await User.query(on: request.db)
            .filter(\.$email == basic.username)
            .first(),
              try Bcrypt.verify(basic.password, created: user.passwordHash)
        else { return }
        request.auth.login(user)
    }
}

// Opaque API tokens for clients, stored in their own table.
struct TokenAuthenticator: AsyncBearerAuthenticator {
    func authenticate(bearer: BearerAuthorization, for request: Request) async throws {
        guard let token = try await UserToken.query(on: request.db)
            .filter(\.$value == bearer.token)
            .with(\.$user)
            .first()
        else { return }
        request.auth.login(token.user)
    }
}

// Browser logins use Basic auth; API clients use the bearer token.
let protected = app.grouped(TokenAuthenticator(), User.guardMiddleware())
