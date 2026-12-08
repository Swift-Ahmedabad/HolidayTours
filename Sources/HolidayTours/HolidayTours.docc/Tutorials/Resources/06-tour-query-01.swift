import Fluent
import Vapor

// Decode query parameters into a small request type.
struct TourQuery: Content {
    var minPrice: Int?
    var maxDuration: Int?
    var sort: String?
}

func index(req: Request) async throws -> [Tour] {
    let filters = try req.query.decode(TourQuery.self)

    var query = Tour.query(on: req.db)

    if let minPrice = filters.minPrice {
        query = query.filter(\.$priceCents >= minPrice)
    }
    if let maxDuration = filters.maxDuration {
        query = query.filter(\.$durationDays <= maxDuration)
    }

    switch filters.sort {
    case "price": query = query.sort(\.$priceCents, .ascending)
    case "duration": query = query.sort(\.$durationDays, .descending)
    default: query = query.sort(\.$name, .ascending)
    }

    return try await query.all()
}

// GET /destinations/:destinationID/tours?minPrice=10000&sort=price
