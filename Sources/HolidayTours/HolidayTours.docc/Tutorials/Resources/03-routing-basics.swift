import Vapor

// A route maps an HTTP method + path to an async handler.
app.get("hello") { req async -> String in
    "Hello, world!"
}

// Path segments starting with `:` are parameters, read from the request.
app.get("countries", ":countryID") { req async throws -> Country in
    guard let id = req.parameters.get("countryID", as: UUID.self) else {
        throw Abort(.badRequest, reason: "countryID must be a UUID.")
    }
    guard let country = try await Country.find(id, on: req.db) else {
        throw Abort(.notFound, reason: "No country with that ID.")
    }
    return country
}

// Handlers can throw: Vapor turns an AbortError into an HTTP response
// (404 Not Found in the example above).

// Group routes under a shared prefix instead of repeating it:
let tours = app.grouped("destinations", ":destinationID", "tours")
tours.get { req async throws -> [Tour] in
    try await Tour.query(on: req.db).all()
}
