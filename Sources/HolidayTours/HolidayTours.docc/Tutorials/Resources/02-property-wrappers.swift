import Fluent
import Vapor

// The property wrappers from this chapter, annotated on model code.

final class Country: Model, Content {
    static let schema = "countries"         // the table name

    @ID(key: .id)                           // primary key; Fluent generates the UUID on create
    var id: UUID?

    @Field(key: "name")                     // a regular, non-optional column
    var name: String

    @Children(for: \.$country)              // one-to-many; not a column, it runs a query
    var destinations: [HolidayDestination]

    init() {}
}

final class HolidayDestination: Model, Content {
    static let schema = "holiday_destinations"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "summary")
    var summary: String

    @Parent(key: "country_id")             // many-to-one; stored as a foreign-key column
    var country: Country

    init() {}
}

// Useful later, but not needed yet:
//
//     @OptionalField(key: "website") var website: String?            // nullable column
//     @Timestamp(key: "created_at", on: .create) var createdAt: Date?
//     @Enum(key: "difficulty") var difficulty: Difficulty
//     @Siblings(through: TourTag.self, from: \.$tour, to: \.$tag) var tags: [Tag]
