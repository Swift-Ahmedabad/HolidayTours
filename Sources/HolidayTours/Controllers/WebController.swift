import Fluent
import Vapor

/// Renders HTML pages with Leaf for browsing countries, holiday destinations, and tours.
struct WebController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        routes.get(use: index)

        let web = routes.grouped("web")
        web.get("countries", ":countryID", use: destinations)
        web.get("destinations", ":destinationID", use: tours)
    }

    /// `GET /` — renders `Resources/Views/index.leaf` with every country and its destination count.
    func index(req: Request) async throws -> View {
        let countries = try await Country.query(on: req.db)
            .with(\.$destinations)
            .sort(\.$name)
            .all()

        let rows = try countries.map { country in
            let id = try country.requireID()
            return CountryRow(
                id: id.uuidString,
                name: country.name,
                isoCode: country.isoCode,
                destinationCount: country.destinations.count
            )
        }
        return try await req.view.render("index", IndexContext(countries: rows))
    }

    /// `GET /web/countries/:countryID` — renders `Resources/Views/destinations.leaf`.
    func destinations(req: Request) async throws -> View {
        guard let countryID = req.parameters.get("countryID", as: UUID.self),
              let country = try await Country.find(countryID, on: req.db) else {
            throw Abort(.notFound, reason: "No country with that ID.")
        }

        let destinations = try await country.$destinations.query(on: req.db)
            .with(\.$tours)
            .sort(\.$name)
            .all()

        let destinationRows = try destinations.map { destination in
            let id = try destination.requireID()
            return DestinationRow(
                id: id.uuidString,
                name: destination.name,
                summary: destination.summary,
                tourCount: destination.tours.count
            )
        }

        let countryRow = CountryRow(
            id: try country.requireID().uuidString,
            name: country.name,
            isoCode: country.isoCode,
            destinationCount: destinationRows.count
        )

        return try await req.view.render(
            "destinations",
            DestinationsContext(country: countryRow, destinations: destinationRows)
        )
    }

    /// `GET /web/destinations/:destinationID` — renders `Resources/Views/tours.leaf`.
    func tours(req: Request) async throws -> View {
        guard let destinationID = req.parameters.get("destinationID", as: UUID.self),
              let destination = try await HolidayDestination.find(destinationID, on: req.db) else {
            throw Abort(.notFound, reason: "No holiday destination with that ID.")
        }

        let country = try await destination.$country.get(on: req.db)
        let tours = try await destination.$tours.query(on: req.db)
            .sort(\.$name)
            .all()

        let tourRows = tours.map { tour in
            let dollars = tour.priceCents / 100
            let cents = abs(tour.priceCents % 100)
            let formattedPrice = "$\(dollars).\(cents < 10 ? "0" : "")\(cents)"
            return TourRow(
                name: tour.name,
                details: tour.details,
                durationDays: tour.durationDays,
                formattedPrice: formattedPrice
            )
        }

        let countryRow = CountryRow(
            id: try country.requireID().uuidString,
            name: country.name,
            isoCode: country.isoCode,
            destinationCount: 0
        )
        let destinationRow = DestinationRow(
            id: try destination.requireID().uuidString,
            name: destination.name,
            summary: destination.summary,
            tourCount: tourRows.count
        )

        return try await req.view.render(
            "tours",
            ToursContext(country: countryRow, destination: destinationRow, tours: tourRows)
        )
    }
}

// MARK: - View contexts

private extension WebController {
    struct CountryRow: Encodable, Sendable {
        let id: String
        let name: String
        let isoCode: String
        let destinationCount: Int
    }

    struct DestinationRow: Encodable, Sendable {
        let id: String
        let name: String
        let summary: String
        let tourCount: Int
    }

    struct TourRow: Encodable, Sendable {
        let name: String
        let details: String
        let durationDays: Int
        let formattedPrice: String
    }

    struct IndexContext: Encodable, Sendable {
        let countries: [CountryRow]
    }

    struct DestinationsContext: Encodable, Sendable {
        let country: CountryRow
        let destinations: [DestinationRow]
    }

    struct ToursContext: Encodable, Sendable {
        let country: CountryRow
        let destination: DestinationRow
        let tours: [TourRow]
    }
}
