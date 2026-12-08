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

// DELETE /destinations/:destinationID/tours/:tourID → 204 No Content
func delete(req: Request) async throws -> HTTPStatus {
    guard let tour = try await Tour.find(req.parameters.get("tourID", as: UUID.self), on: req.db) else {
        throw Abort(.notFound, reason: "No tour with that ID.")
    }
    try await tour.delete(on: req.db)
    return .noContent
}

// Register both in `boot(routes:)`:
// tours.patch(":tourID", use: update)
// tours.delete(":tourID", use: delete)

// Multi-step writes belong in a transaction: either all succeed or none do.
// (Assuming a `TourAuditEntry` Fluent model for recording audit events.)
try await req.db.transaction { db in
    try await tour.update(on: db)
    try await TourAuditEntry(tourID: tour.id!, change: "updated").create(on: db)
}
