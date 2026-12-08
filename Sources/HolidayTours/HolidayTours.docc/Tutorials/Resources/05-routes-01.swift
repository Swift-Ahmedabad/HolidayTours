import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get("hello") { _ in
        "Hello, world!"
    }

    // 🌍 Countries: public reads + create.
    let countries = CountriesController()
    try app.register(collection: countries)
    app.post("countries", use: countries.create)

    // 🏖️ Holiday destinations (nested under countries): public reads + create.
    let destinations = HolidayDestinationsController()
    try app.register(collection: destinations)
    app.post("countries", ":countryID", "destinations", use: destinations.create)

    // 🧭 Tours (nested under destinations): public reads.
    try app.register(collection: ToursController())
}
