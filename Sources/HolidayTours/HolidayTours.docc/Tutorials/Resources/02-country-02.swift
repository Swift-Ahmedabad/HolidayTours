import Fluent
import Vapor

/// A country that offers holiday destinations.
final class Country: Model, Content {
    static let schema = "countries"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    /// ISO 3166-1 alpha-2 country code, e.g. "FR" for France.
    @Field(key: "iso_code")
    var isoCode: String

    /// All holiday destinations inside this country.
    @Children(for: \.$country)
    var destinations: [HolidayDestination]

    init() {}

    init(id: UUID? = nil, name: String, isoCode: String) {
        self.id = id
        self.name = name
        self.isoCode = isoCode
    }
}

extension Country: @unchecked Sendable {}
