import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get("hello") { _ in
        "Hello, world!"
    }

    // 🌍 Countries: reads + create.
    let countries = CountriesController()
    try app.register(collection: countries)
    app.post("countries", use: countries.create)

    // 🏖️ Holiday destinations (nested under countries): reads + create.
    let destinations = HolidayDestinationsController()
    try app.register(collection: destinations)
    app.post("countries", ":countryID", "destinations", use: destinations.create)

    // 🧭 Tours (nested under destinations): reads.
    try app.register(collection: ToursController())
}
