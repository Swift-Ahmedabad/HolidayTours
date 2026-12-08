import Fluent
import SQLKit
import Vapor

// Fluent's SQLite driver also exposes a SQLDatabase, so you can drop to raw SQL
// for queries the Fluent query builder doesn't model (CTEs, window functions, ...).
struct CountryTourCount: Content {
    let country: String
    let tours: Int
}

func toursPerCountry(req: Request) async throws -> [CountryTourCount] {
    guard let sql = req.db as? any SQLDatabase else {
        throw Abort(.internalServerError, reason: "Database is not SQL-backed.")
    }

    let rows = try await sql.raw("""
        SELECT c.name AS country, COUNT(t.id) AS tours
        FROM countries c
        JOIN holiday_destinations d ON d.country_id = c.id
        JOIN tours t ON t.destination_id = d.id
        GROUP BY c.id
        ORDER BY tours DESC
        """).all(decoding: CountryTourCount.self)

    return rows
}

// Register it like any other route:
//
//     app.get("reports", "tours-per-country", use: toursPerCountry)
//
// Always parameterize user input instead of interpolating it into the SQL:
//
//     try await sql.raw("SELECT * FROM tours WHERE price_cents < \(bind: 20000)").all()
