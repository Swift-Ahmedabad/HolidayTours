import Fluent

struct CreateTour: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema(Tour.schema)
            .id()
            .field("name", .string, .required)
            .field("details", .string, .required)
            .field("duration_days", .int, .required)
            .field("price_cents", .int, .required)
            .field("destination_id", .uuid, .required, .references(HolidayDestination.schema, .id))
            .create()
    }

    func revert(on database: Database) async throws {
        try await database.schema(Tour.schema).delete()
    }
}
