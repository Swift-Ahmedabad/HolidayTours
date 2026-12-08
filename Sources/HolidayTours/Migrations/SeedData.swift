import Fluent
import Foundation

/// Populates the database with a few example countries, destinations, and tours.
struct SeedData: AsyncMigration {
    // Stable identifiers so examples are easy to reproduce.
    static let franceID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    static let japanID = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    static let kenyaID = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

    static let parisID = UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!
    static let kyotoID = UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!
    static let savannaID = UUID(uuidString: "cccccccc-cccc-cccc-cccc-cccccccccccc")!

    func prepare(on database: Database) async throws {
        // Countries
        try await Country(id: Self.franceID, name: "France", isoCode: "FR").create(on: database)
        try await Country(id: Self.japanID, name: "Japan", isoCode: "JP").create(on: database)
        try await Country(id: Self.kenyaID, name: "Kenya", isoCode: "KE").create(on: database)

        // Holiday destinations
        try await HolidayDestination(
            id: Self.parisID,
            name: "Paris",
            summary: "The City of Light: art, cafés, and world-famous landmarks.",
            countryID: Self.franceID
        ).create(on: database)

        try await HolidayDestination(
            id: Self.kyotoID,
            name: "Kyoto",
            summary: "Japan's former capital, full of temples, gardens, and geisha culture.",
            countryID: Self.japanID
        ).create(on: database)

        try await HolidayDestination(
            id: Self.savannaID,
            name: "Maasai Mara",
            summary: "Vast savanna reserves famous for the Great Migration and big five game.",
            countryID: Self.kenyaID
        ).create(on: database)

        // Tours
        try await Tour(
            name: "Paris in a Day",
            details: "Eiffel Tower, Seine cruise, and Louvre highlights.",
            durationDays: 1,
            priceCents: 12900,
            destinationID: Self.parisID
        ).create(on: database)

        try await Tour(
            name: "Paris Food Walk",
            details: "Guided tasting tour of classic French pastries and markets.",
            durationDays: 3,
            priceCents: 18900,
            destinationID: Self.parisID
        ).create(on: database)

        try await Tour(
            name: "Kyoto Temples",
            details: "Visit Kinkaku-ji, Fushimi Inari, and Kiyomizu-dera.",
            durationDays: 2,
            priceCents: 15500,
            destinationID: Self.kyotoID
        ).create(on: database)

        try await Tour(
            name: "Maasai Mara Safari",
            details: "Full-day game drive with a ranger in 4x4 vehicles.",
            durationDays: 1,
            priceCents: 22000,
            destinationID: Self.savannaID
        ).create(on: database)
    }

    func revert(on database: Database) async throws {
        try await Tour.query(on: database).delete()
        try await HolidayDestination.query(on: database).delete()
        try await Country.query(on: database).delete()
    }
}
