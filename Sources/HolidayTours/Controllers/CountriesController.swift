import Fluent
import Vapor

/// Lists countries and creates new ones.
struct CountriesController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let countries = routes.grouped("countries")
        countries.get(use: index)
        countries.get(":countryID", use: show)
    }

    /// `GET /countries`
    func index(req: Request) async throws -> [Country] {
        try await Country.query(on: req.db).all()
    }

    /// `GET /countries/:countryID`
    func show(req: Request) async throws -> Country {
        guard let countryID = req.parameters.get("countryID", as: UUID.self),
              let country = try await Country.find(countryID, on: req.db) else {
            throw Abort(.notFound, reason: "No country with that ID.")
        }
        return country
    }

    /// `POST /countries` — create a country. Returns `201 Created`.
    func create(req: Request) async throws -> Response {
        let payload = try req.content.decode(CreateCountryRequest.self)

        guard !payload.name.isEmpty else {
            throw Abort(.badRequest, reason: "name is required.")
        }
        guard !payload.isoCode.isEmpty else {
            throw Abort(.badRequest, reason: "isoCode is required.")
        }

        let country = Country(name: payload.name, isoCode: payload.isoCode)
        try await country.create(on: req.db)
        return try await country.encodeResponse(status: .created, for: req)
    }
}
