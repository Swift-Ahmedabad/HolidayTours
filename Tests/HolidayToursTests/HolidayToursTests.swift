import XCTVapor
@testable import HolidayTours

final class HolidayToursTests: XCTestCase {
    private func makeApp() async throws -> Application {
        let app = try await Application.make(.testing)
        // Use a throwaway on-disk SQLite file for the test run.
        let tmp = NSTemporaryDirectory() + UUID().uuidString + ".sqlite"
        setenv("DATABASE_PATH", tmp, 1)
        addTeardownBlock {
            try await app.asyncShutdown()
            try? FileManager.default.removeItem(atPath: tmp)
        }
        try await configure(app)
        return app
    }

    func testCountriesListing() async throws {
        let app = try await makeApp()
        try await app.testable().test(.GET, "countries", afterResponse: { res async in
            XCTAssertEqual(res.status, .ok)
            XCTAssertTrue(res.body.string.contains("France"))
        })
    }

    func testCreateCountryRequiresAuth() async throws {
        let app = try await makeApp()
        let body = ByteBuffer(string: #"{"name":"Spain","isoCode":"ES"}"#)
        // No bearer token -> 401
        try await app.testable().test(.POST, "countries", headers: ["Content-Type": "application/json"], body: body, afterResponse: { res async in
            XCTAssertEqual(res.status, .unauthorized)
        })
    }

    func testCreateCountry() async throws {
        let app = try await makeApp()
        let body = ByteBuffer(string: #"{"name":"Spain","isoCode":"ES"}"#)
        try await app.testable().test(
            .POST, "countries",
            headers: ["Authorization": "Bearer secret", "Content-Type": "application/json"],
            body: body,
            afterResponse: { res async in
                XCTAssertEqual(res.status, .created)
                XCTAssertTrue(res.body.string.contains("Spain"))
                XCTAssertTrue(res.body.string.contains("ES"))
            }
        )
    }
}
