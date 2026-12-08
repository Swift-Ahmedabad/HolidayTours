import Vapor

/// JSON body for `POST /countries`.
struct CreateCountryRequest: Content {
    var name: String
    /// ISO 3166-1 alpha-2 country code, e.g. "FR".
    var isoCode: String
}

/// JSON body for `POST /countries/:countryID/destinations`.
/// The parent `countryID` is taken from the URL path.
struct CreateHolidayDestinationRequest: Content {
    var name: String
    var summary: String
}

/// JSON body for `POST /countries/:countryID/destinations/:destinationID/tours`.
/// The parent `destinationID` is taken from the URL path.
struct CreateTourRequest: Content {
    var name: String
    var details: String
    var durationDays: Int
    /// Price in the smallest currency unit (e.g. cents).
    var priceCents: Int
}
