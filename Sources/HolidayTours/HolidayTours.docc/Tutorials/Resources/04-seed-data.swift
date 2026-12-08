import Fluent
import Foundation

/// Populates the database with a few example countries, destinations, and tours.
struct SeedData: AsyncMigration {
    // Stable identifiers so examples are easy to reproduce.
    static let franceID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    static let parisID = UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!

    func prepare(on database: Database) async throws {
        let france = Country(id: Self.franceID, name: "France", isoCode: "FR")
        try await france.create(on: database)

        try await HolidayDestination(
            id: Self.parisID,
            name: "Paris",
            summary: "The City of Light: art, cafés, and world-famous landmarks.",
            countryID: Self.franceID
        ).create(on: database)

        try await Tour(
            name: "Paris in a Day",
            details: "Eiffel Tower, Seine cruise, and Louvre highlights.",
            durationDays: 1,
            priceCents: 12900,
            destinationID: Self.parisID
        ).create(on: database)

        // ...add more seeds as needed
    }

    func revert(on database: Database) async throws {
        try await Tour.query(on: database).delete()
        try await HolidayDestination.query(on: database).delete()
        try await Country.query(on: database).delete()
    }
}
