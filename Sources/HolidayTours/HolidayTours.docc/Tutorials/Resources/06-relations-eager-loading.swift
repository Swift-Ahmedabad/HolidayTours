import Fluent

// Eager loading avoids the N+1 problem: instead of one query per
// destination, Fluent runs a single extra query for all children.
let destinations = try await HolidayDestination.query(on: req.db)
    .with(\.$tours)
    .all()

for destination in destinations {
    for tour in destination.tours {   // already loaded: no extra query
        print(tour.name)
    }
}

// Chain eager loaders through a parent relation.
let tours = try await Tour.query(on: req.db)
    .with(\.$destination) { destination in
        destination.with(\.$country)
    }
    .all()

// Many-to-many later: a Tag model plus a pivot model, exposed with @Siblings.
//
//     @Siblings(through: TourTag.self, from: \.$tour, to: \.$tag)
//     var tags: [Tag]
