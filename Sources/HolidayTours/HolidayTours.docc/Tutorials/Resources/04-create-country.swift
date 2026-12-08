import Fluent

struct CreateCountry: AsyncMigration {
    func prepare(on database: Database) async throws {
        try await database.schema(Country.schema)
            .id()
            .field("name", .string, .required)
            .field("iso_code", .string, .required)
            .unique(on: "iso_code")
            .create()
    }

    func revert(on database: Database) async throws {
        try await database.schema(Country.schema).delete()
    }
}
