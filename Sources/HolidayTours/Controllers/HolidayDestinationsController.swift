import Fluent
import Vapor

/// Lists holiday destinations for a given country and creates new ones.
struct HolidayDestinationsController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let destinations = routes.grouped("countries", ":countryID", "destinations")
        destinations.get(use: index)
        destinations.get(":destinationID", use: show)
    }

    /// `GET /countries/:countryID/destinations`
    func index(req: Request) async throws -> [HolidayDestination] {
        guard let countryID = req.parameters.get("countryID", as: UUID.self),
              let country = try await Country.find(countryID, on: req.db) else {
            throw Abort(.notFound, reason: "No country with that ID.")
        }
        return try await country.$destinations.query(on: req.db).all()
    }

    /// `GET /countries/:countryID/destinations/:destinationID`
    func show(req: Request) async throws -> HolidayDestination {
        guard let destinationID = req.parameters.get("destinationID", as: UUID.self),
              let destination = try await HolidayDestination.find(destinationID, on: req.db) else {
            throw Abort(.notFound, reason: "No holiday destination with that ID.")
        }
        return destination
    }

    /// `POST /countries/:countryID/destinations` — create a holiday destination. Returns `201 Created`.
    func create(req: Request) async throws -> Response {
        guard let countryID = req.parameters.get("countryID", as: UUID.self),
              try await Country.find(countryID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "No country with that ID.")
        }

        let payload = try req.content.decode(CreateHolidayDestinationRequest.self)
        guard !payload.name.isEmpty else {
            throw Abort(.badRequest, reason: "name is required.")
        }

        let destination = HolidayDestination(
            name: payload.name,
            summary: payload.summary,
            countryID: countryID
        )
        try await destination.create(on: req.db)
        return try await destination.encodeResponse(status: .created, for: req)
    }
}
