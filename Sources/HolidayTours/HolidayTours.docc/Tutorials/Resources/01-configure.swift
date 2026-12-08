import Vapor

public func configure(_ app: Application) async throws {
    // (Database and middleware setup is added in later chapters.)
    try routes(app)
}
