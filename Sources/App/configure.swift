import Vapor

public func configure(_ app: Application) throws {
    // Configure the server port (only used in production, not testing)
    app.http.server.configuration.port = 8080

    // Register routes
    try routes(app)
}
