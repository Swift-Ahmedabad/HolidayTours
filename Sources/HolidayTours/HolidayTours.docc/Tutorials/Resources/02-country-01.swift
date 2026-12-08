import Fluent
import Vapor

/// A country that offers holiday destinations.
final class Country: Model {
    static let schema = "countries"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    /// ISO 3166-1 alpha-2 country code, e.g. "FR" for France.
    @Field(key: "iso_code")
    var isoCode: String

    init() {}
}
