import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get("hello") { _ in
        "Hello, world!"
    }

    // 🍃 HTML pages rendered with Leaf (`GET /`, `/web/countries/:id`, `/web/destinations/:id`).
    try app.register(collection: WebController())

    let apiToken = Environment.get("API_TOKEN") ?? "secret"
    let authenticated = app.grouped(BearerTokenAuthMiddleware(token: apiToken))

    let countries = CountriesController()
    try app.register(collection: countries)
    authenticated.post("countries", use: countries.create)

    let destinations = HolidayDestinationsController()
    try app.register(collection: destinations)
    authenticated.post("countries", ":countryID", "destinations", use: destinations.create)

    try authenticated.register(collection: ToursController())
}
