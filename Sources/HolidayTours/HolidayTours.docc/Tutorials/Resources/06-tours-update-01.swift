import Fluent
import Vapor

// PATCH /destinations/:destinationID/tours/:tourID
func update(req: Request) async throws -> Tour {
    guard let tour = try await Tour.find(req.parameters.get("tourID", as: UUID.self), on: req.db) else {
        throw Abort(.notFound, reason: "No tour with that ID.")
    }

    let payload = try req.content.decode(UpdateTourRequest.self)
    tour.name = payload.name ?? tour.name
    tour.priceCents = payload.priceCents ?? tour.priceCents
    try await tour.update(on: req.db)
    return tour
}

// Register it in `boot(routes:)`:
// tours.patch(":tourID", use: update)
