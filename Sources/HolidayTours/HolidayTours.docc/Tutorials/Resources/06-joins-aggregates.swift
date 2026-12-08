import Fluent
import SQLKit
import Vapor

// Aggregates over the whole result set:
let tourCount = try await Tour.query(on: req.db).count()
let totalCents = try await Tour.query(on: req.db).sum(\.$priceCents)
let averageCents = try await Tour.query(on: req.db).average(\.$priceCents)

// Joins let you filter and sort a parent by columns of a child table.
let destinationsWithCheapTours = try await HolidayDestination.query(on: req.db)
    .join(Tour.self, on: \Tour.$destination.$id == \HolidayDestination.$id)
    .filter(Tour.self, \.$priceCents < 20_000)
    .unique()                       // one destination per matching tour
    .sort(\.$name)
    .all()

// For grouped reports (GROUP BY / HAVING), drop to SQLKit.
struct DestinationReport: Content {
    let name: String
    let tours: Int
    let averagePrice: Int?
}

func report(req: Request) async throws -> [DestinationReport] {
    guard let sql = req.db as? any SQLDatabase else {
        throw Abort(.internalServerError, reason: "Database is not SQL-backed.")
    }

    return try await sql.raw("""
        SELECT d.name, COUNT(*) AS tours, AVG(t.price_cents) AS averagePrice
        FROM holiday_destinations d
        JOIN tours t ON t.destination_id = d.id
        GROUP BY d.id
        HAVING COUNT(*) > 1
        ORDER BY averagePrice DESC
        """).all(decoding: DestinationReport.self)
}
