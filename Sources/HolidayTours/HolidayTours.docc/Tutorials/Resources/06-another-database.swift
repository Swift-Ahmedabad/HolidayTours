// Package.swift: swap the driver, keep Fluent.
//
//   .package(url: "https://github.com/vapor/fluent-postgres-driver.git", from: "2.9.0"),
//   .product(name: "FluentPostgresDriver", package: "fluent-postgres-driver"),

// configure.swift: point Fluent at PostgreSQL.
import FluentPostgresDriver

app.databases.use(.postgres(
    hostname: Environment.get("DB_HOST") ?? "localhost",
    port: Environment.get("DB_PORT").flatMap(Int.init) ?? 5432,
    username: Environment.get("DB_USER") ?? "vapor",
    password: Environment.get("DB_PASSWORD") ?? "vapor",
    database: Environment.get("DB_NAME") ?? "holidaytours"
), as: .psql)

// Models, migrations and routes stay exactly the same.
