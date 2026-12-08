import Fluent

struct CreateHolidayDestination: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema(HolidayDestination.schema)
            .id()
            .field("name", .string, .required)
            .field("summary", .string, .required)
            .field("country_id", .uuid, .required, .references(Country.schema, .id))
            .create()
    }

    func revert(on database: Database) async throws {
        try await database.schema(HolidayDestination.schema).delete()
    }
}
