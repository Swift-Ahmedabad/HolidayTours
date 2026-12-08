import FluentSQLiteDriver
import XCTVapor
@testable import HolidayTours

final class TourAPITests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        app.databases.use(.sqlite(.memory), as: .sqlite)
        app.migrations.add(CreateCountry())
        app.migrations.add(CreateHolidayDestination())
        app.migrations.add(CreateTour())
        try await app.autoMigrate()
        try routes(app)
    }

    override func tearDown() async throws {
        try await app.autoRevert()
        try await app.asyncShutdown()
    }

    func testCreateTour() async throws {
        let country = Country(name: "Japan", isoCode: "JP")
        try await country.create(on: app.db)

        let destination = HolidayDestination(
            name: "Kyoto",
            summary: "Temples and tea houses",
            countryID: country.id!
        )
        try await destination.create(on: app.db)

        try await app.testable().test(
            .POST, "/destinations/\(destination.id!)/tours",
            headers: ["Authorization": "Bearer secret", "Content-Type": "application/json"],
            body: ByteBuffer(string: #"{"name":"Tea ceremony","details":"...","durationDays":2,"priceCents":5000}"#),
            afterResponse: { res async in
                XCTAssertEqual(res.status, .created)
                XCTAssertTrue(res.body.string.contains("Tea ceremony"))
            }
        )
    }
}
