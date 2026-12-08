import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get("hello") { _ in
        "Hello, world!"
    }

    // 🌍 Countries: reads.
    let countries = CountriesController()
    try app.register(collection: countries)

    // 🏖️ Holiday destinations (nested under countries): reads.
    let destinations = HolidayDestinationsController()
    try app.register(collection: destinations)

    // 🧭 Tours (nested under destinations): reads.
    try app.register(collection: ToursController())
}
