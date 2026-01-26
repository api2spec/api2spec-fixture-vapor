import Vapor

struct HealthStatus: Content {
    let status: String
    let version: String
}

struct User: Content {
    var id: Int?
    let name: String
    let email: String
}

struct Post: Content {
    var id: Int?
    let userId: Int
    let title: String
    let body: String
}
