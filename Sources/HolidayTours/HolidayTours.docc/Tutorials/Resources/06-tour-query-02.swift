import Fluent
import Vapor

// Decode query parameters into a small request type.
struct TourQuery: Content {
    var minPrice: Int?
    var maxDuration: Int?
    var sort: String?
}

func index(req: Request) async throws -> Page<Tour> {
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

    // `PageRequest` decodes ?page=&per= itself (defaults: page 1, 10 per page).
    // `paginate` runs a count query plus a ranged query and returns the
    // items together with metadata (page, per, total).
    let pageRequest = try req.query.decode(PageRequest.self)
    return try await query.paginate(pageRequest)
}

// GET /destinations/:destinationID/tours?minPrice=10000&sort=price&page=2&per=10
