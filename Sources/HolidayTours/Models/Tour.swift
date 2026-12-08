import Fluent
import Vapor

/// A bookable tour at a `HolidayDestination`.
final class Tour: Model, Content {
    static let schema = "tours"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Field(key: "details")
    var details: String

    /// Number of days the tour lasts.
    @Field(key: "duration_days")
    var durationDays: Int

    /// Price in the smallest currency unit (e.g. cents) to avoid floating-point rounding.
    @Field(key: "price_cents")
    var priceCents: Int

    /// The destination this tour belongs to.
    @Parent(key: "destination_id")
    var destination: HolidayDestination

    init() {}

    init(
        id: UUID? = nil,
        name: String,
        details: String,
        durationDays: Int,
        priceCents: Int,
        destinationID: HolidayDestination.IDValue
    ) {
        self.id = id
        self.name = name
        self.details = details
        self.durationDays = durationDays
        self.priceCents = priceCents
        self.$destination.id = destinationID
    }
}

extension Tour: @unchecked Sendable {}
