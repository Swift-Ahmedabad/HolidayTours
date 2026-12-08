import Fluent
import Vapor

/// Lists tours for a given holiday destination and creates new ones.
struct ToursController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let tours = routes.grouped("countries", ":countryID", "destinations", ":destinationID", "tours")
        tours.get(use: index)
        tours.post(use: create)

        // A convenience listing that isn't nested under a country.
        let flatTours = routes.grouped("destinations", ":destinationID", "tours")
        flatTours.get(use: indexFlat)
        flatTours.post(use: createFlat)
    }

    /// `GET /countries/:countryID/destinations/:destinationID/tours`
    func index(req: Request) async throws -> [Tour] {
        try await tours(for: req)
    }

    /// `GET /destinations/:destinationID/tours`
    func indexFlat(req: Request) async throws -> [Tour] {
        try await tours(for: req)
    }

    /// `POST /countries/:countryID/destinations/:destinationID/tours` — create a tour. Returns `201 Created`.
    func create(req: Request) async throws -> Response {
        try await createTour(req)
    }

    /// `POST /destinations/:destinationID/tours` — create a tour (flat). Returns `201 Created`.
    func createFlat(req: Request) async throws -> Response {
        try await createTour(req)
    }

    private func createTour(_ req: Request) async throws -> Response {
        guard let destinationID = req.parameters.get("destinationID", as: UUID.self),
              try await HolidayDestination.find(destinationID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "No holiday destination with that ID.")
        }

        let payload = try req.content.decode(CreateTourRequest.self)
        guard !payload.name.isEmpty else {
            throw Abort(.badRequest, reason: "name is required.")
        }

        let tour = Tour(
            name: payload.name,
            details: payload.details,
            durationDays: payload.durationDays,
            priceCents: payload.priceCents,
            destinationID: destinationID
        )
        try await tour.create(on: req.db)
        return try await tour.encodeResponse(status: .created, for: req)
    }

    private func tours(for req: Request) async throws -> [Tour] {
        guard let destinationID = req.parameters.get("destinationID", as: UUID.self),
              let destination = try await HolidayDestination.find(destinationID, on: req.db) else {
            throw Abort(.notFound, reason: "No holiday destination with that ID.")
        }
        return try await destination.$tours.query(on: req.db).all()
    }
}
