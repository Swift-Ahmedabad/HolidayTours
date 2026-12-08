# What to explore next

You've built a complete Vapor app: a SQLite-backed travel catalog with countries, holiday destinations, tours, middleware for logging and auth, and hands-on SQL. Here are concrete next steps, roughly in order of increasing ambition.

## Extend the API

The tutorial builds read + create (`GET` + `POST`) endpoints; `POST /countries`, `POST /countries/:countryID/destinations`, and `POST .../tours` already persist new rows with `model.create(on:)`, decode JSON DTOs, return `201 Created`, and are protected by `BearerTokenAuthMiddleware`. Add `PUT`/`PATCH` update and `DELETE` routes, decode bodies into `Codable`, persist with `model.save(on:)` / `model.update(on:)` / `model.delete(on:)`, return `200`/`201`/`204 No Content`/`404 Not Found`, validate input, and wrap multi-step writes in `req.db.transaction { db in ... }`.

Add filtering, sorting, and pagination too: `filter`, `sort`, `range`, and `req.query.decode(PageRequest.self)` + `query.paginate(...)`.

## Real authentication & authorization

Replace the shared `API_TOKEN` demo with **Vapor's authentication** APIs. Build a `User` model, hash passwords with `Bcrypt`, and use `Authenticatable`, `BasicAuthenticator`, `BearerAuthenticator`, or `SessionAuthenticator`. Store opaque API tokens in a database table, add scopes/roles, and protect routes with `app.grouped(UserAuthenticator(), User.guardMiddleware())`. See `AsyncMiddleware`, `Authenticatable`, and Vapor's `Auth` module.

## Sessions & cookies

Add `app.sessions.use(.memory)` (or `.fluent` for persistence), `app.middleware.use(app.sessions.middleware)`, and log users in with `req.session`. Combine with `SessionAuthenticator` for classic web login flows.

## SQL & SQLKit

Fluent is great until you need a query it doesn't model. Fluent's SQLite driver exposes a `SQLDatabase`, so `req.db as? any SQLDatabase` gets you raw SQL with safe bindings: `sql.raw("SELECT ... WHERE price_cents < \(bind: 20000)")`. Use it for CTEs, window functions, and reporting queries, and compare the SQL Fluent logs (at `debug` level) with your own. Explore the database directly with the `sqlite3` CLI: `.schema`, joins, `GROUP BY`, `EXPLAIN QUERY PLAN` before/after adding an index, and `PRAGMA foreign_keys`.

## Queries, relations, and transactions

Go deeper with **Fluent**: `filter`, `sort`, `range`/pagination (`req.query.decode(PageRequest.self)` + `query.paginate`), eager loading `with(\.$country)`, `join`, `group`, `count`, and `children`. Wrap multi-step writes in `req.db.transaction { db in ... }`. Add **migrations** for schema evolution, and indexes for performance. Swap SQLite for PostgreSQL/MySQL by changing the driver (`fluent-postgres-driver`, `fluent-mysql-driver`) — your models and routes stay the same.

## Middleware & interceptors

Build more interceptors: request IDs + tracing (OpenTelemetry), rate limiting, compression, security headers, `CORSMiddleware`, `FileMiddleware`, `RouteLoggingMiddleware`, error mapping (`Middleware` that converts thrown `Abort`s into custom JSON), and metrics. Understand ordering: `app.middleware.use(_:at:)` with `.beginning`/`.end`, and `app.grouped(...)` for per-route middleware. Vapor also exposes `app.lifecycle` hooks for startup/shutdown work.

## Logging & observability

Vapor logs through **SwiftLog**: `LoggingSystem.bootstrap(from: &env)` in the entry point, `LOG_LEVEL` to control verbosity (`trace` … `critical`), `app.logger` for global logs, and `req.logger` for per-request logs that carry the request id. Add structured metadata, try a JSON log handler in production, expose metrics, add a `GET /health` endpoint, and wire up OpenTelemetry tracing.

## Validation & error handling

Conform request payloads to `Validatable`, `validate()`, throw `Abort(.badRequest, reason:)`, conform your own error types to `AbortError`, and customize the JSON error shape. Add `Content-Security-Policy`-friendly responses where relevant.

## Testing

Write **XCTVapor** tests (`@testable import`, `app.testable().test(...)`) against an in-memory SQLite database (`.sqlite(.memory)`), `await app.autoRevert()` / `app.autoMigrate()`, and assert on status, headers, and decoded `Content`. Add contract tests for middleware and migrations.

## Content negotiation, OpenAPI & clients

Serve JSON + other formats, document your API with **VaporToOpenAPI** / **swift-openapi-generator**, and generate a type-safe client for your iOS/macOS app. Consider `vapor/apns`, `vapor/jwt`, `vapor/queues`, and `vapor/redis` for push, tokens, background jobs, and caching.

## Deployment

Containerize with Docker (`vapor/template` ships a `Dockerfile`), run `swift build -c release`, configure via environment variables, run `app.migrations` on boot (or the `migrate` command in your deploy step), add health-check endpoints (`GET /health`), structured logging, and ship to Fly.io, Railway, Render, or your own Linux server. Back up SQLite or move to PostgreSQL for concurrent writers.

## Keep learning

- Vapor docs: https://docs.vapor.codes
- Fluent docs: https://docs.vapor.codes/fluent/overview/
- SQLite docs: https://www.sqlite.org/docs.html
- SwiftLog: https://github.com/apple/swift-log
- Swift on Server: https://www.swift.org/server/
- Swift-DocC: https://www.swift.org/documentation/docc/
