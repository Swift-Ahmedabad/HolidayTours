import Fluent
import Vapor

/// A holiday destination (city, region, or landmark) inside a `Country`.
final class HolidayDestination: Model, Content {
    static let schema = "holiday_destinations"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Field(key: "summary")
    var summary: String

    /// The country this destination belongs to.
    @Parent(key: "country_id")
    var country: Country

    /// All tours offered at this destination.
    @Children(for: \.$destination)
    var tours: [Tour]

    init() {}

    init(id: UUID? = nil, name: String, summary: String, countryID: Country.IDValue) {
        self.id = id
        self.name = name
        self.summary = summary
        self.$country.id = countryID
    }
}

extension HolidayDestination: @unchecked Sendable {}
