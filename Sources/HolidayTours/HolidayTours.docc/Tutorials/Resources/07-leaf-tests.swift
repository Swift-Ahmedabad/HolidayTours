import XCTVapor
@testable import HolidayTours

// Verify Leaf routes in Tests/HolidayToursTests/HolidayToursTests.swift:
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
