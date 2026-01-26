import XCTVapor
@testable import App

final class HealthTests: XCTestCase {
    func testHealthEndpoint() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "health") { response in
            XCTAssertEqual(response.status, .ok)
            let health = try response.content.decode(HealthStatus.self)
            XCTAssertEqual(health.status, "ok")
            XCTAssertEqual(health.version, "0.1.0")
        }
    }

    func testHealthReadyEndpoint() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "health/ready") { response in
            XCTAssertEqual(response.status, .ok)
            let health = try response.content.decode(HealthStatus.self)
            XCTAssertEqual(health.status, "ready")
            XCTAssertEqual(health.version, "0.1.0")
        }
    }
}
