import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get("hello") { _ in
        "Hello, world!"
    }

    // 🍃 HTML pages rendered with Leaf (`GET /`, `/web/countries/:id`, `/web/destinations/:id`).
    try app.register(collection: WebController())

    // 🔐 Auth for protected routes: reads of tours + all write (POST) routes.
    let apiToken = Environment.get("API_TOKEN") ?? "secret"
    let authenticated = app.grouped(BearerTokenAuthMiddleware(token: apiToken))

    // 🌍 Countries: public reads; create is protected.
    let countries = CountriesController()
    try app.register(collection: countries)
    authenticated.post("countries", use: countries.create)

    // 🏖️ Holiday destinations (nested under countries): public reads; create is protected.
    let destinations = HolidayDestinationsController()
    try app.register(collection: destinations)
    authenticated.post("countries", ":countryID", "destinations", use: destinations.create)

    // 🧭 Tours (nested under destinations): protected reads + create.
    try authenticated.register(collection: ToursController())
}
