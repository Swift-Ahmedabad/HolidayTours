import Fluent
import Vapor

// Every create handler follows the same flow; ToursController.create is shown.
// POST /countries/:countryID/destinations/:destinationID/tours

func create(req: Request) async throws -> Response {
    // 1. Read the parent id from the path and make sure the parent exists.
    guard let destinationID = req.parameters.get("destinationID", as: UUID.self),
          try await HolidayDestination.find(destinationID, on: req.db) != nil else {
        throw Abort(.notFound, reason: "No holiday destination with that ID.")
    }

    // 2. Decode the DTO (not the model) and validate the input.
    let payload = try req.content.decode(CreateTourRequest.self)
    guard !payload.name.isEmpty else {
        throw Abort(.badRequest, reason: "name is required.")
    }

    // 3. Build the model. The parent id comes from the path, never the body.
    let tour = Tour(
        name: payload.name,
        details: payload.details,
        durationDays: payload.durationDays,
        priceCents: payload.priceCents,
        destinationID: destinationID
    )

    // 4. Insert, then return 201 Created with the new JSON representation.
    try await tour.create(on: req.db)
    return try await tour.encodeResponse(status: .created, for: req)
}

// ToursController exposes this as `create` (nested) and `createFlat` (flat);
// both delegate to the same private `createTour(_:)`.
