import Fluent
import SQLKit

struct NotSQLDatabase: Error {}

// Fluent's schema builder models unique indexes, so a plain index on a
// foreign key goes through SQLKit on the same database connection.
struct AddTourDestinationIndex: AsyncMigration {
    func prepare(on database: Database) async throws {
        guard let sql = database as? any SQLDatabase else { throw NotSQLDatabase() }
        try await sql.raw("CREATE INDEX IF NOT EXISTS idx_tours_destination_id ON tours (destination_id)").run()
    }

    func revert(on database: Database) async throws {
        guard let sql = database as? any SQLDatabase else { throw NotSQLDatabase() }
        try await sql.raw("DROP INDEX IF EXISTS idx_tours_destination_id").run()
    }
}

// Register it after the migrations that create the tables:
// app.migrations.add(AddTourDestinationIndex())
