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
        // Point Leaf at the package's `Resources/Views/` directory even when tests run outside the package root.
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        app.directory.viewsDirectory = packageRoot.appendingPathComponent("Resources/Views/").path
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

    func testHomePageRendersLeafHTML() async throws {
        let app = try await makeApp()
        try await app.testable().test(.GET, "/", afterResponse: { res async in
            XCTAssertEqual(res.status, .ok)
            XCTAssertEqual(res.headers.contentType, .html)
            XCTAssertTrue(res.body.string.contains("<title>Countries"))
            XCTAssertTrue(res.body.string.contains("France"))
            XCTAssertTrue(res.body.string.contains("/web/countries/11111111-1111-1111-1111-111111111111"))
        })
    }

    func testDestinationsAndToursPagesRenderLeafHTML() async throws {
        let app = try await makeApp()
        try await app.testable().test(
            .GET,
            "/web/countries/11111111-1111-1111-1111-111111111111",
            afterResponse: { res async in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(res.headers.contentType, .html)
                XCTAssertTrue(res.body.string.contains("Paris"))
            }
        )

        try await app.testable().test(
            .GET,
            "/web/destinations/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
            afterResponse: { res async in
                XCTAssertEqual(res.status, .ok)
                XCTAssertEqual(res.headers.contentType, .html)
                XCTAssertTrue(res.body.string.contains("Paris in a Day"))
                XCTAssertTrue(res.body.string.contains("$129.00"))
            }
        )
    }
}
