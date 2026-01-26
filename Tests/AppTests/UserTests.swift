import XCTVapor
@testable import App

final class UserTests: XCTestCase {
    // MARK: - GET /users

    func testGetUsers() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users") { response in
            XCTAssertEqual(response.status, .ok)
            let users = try response.content.decode([User].self)
            XCTAssertEqual(users.count, 2)
            XCTAssertEqual(users[0].name, "Alice")
            XCTAssertEqual(users[1].name, "Bob")
        }
    }

    // MARK: - GET /users/:id

    func testGetUserById() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users/1") { response in
            XCTAssertEqual(response.status, .ok)
            let user = try response.content.decode(User.self)
            XCTAssertEqual(user.id, 1)
            XCTAssertEqual(user.name, "Sample User")
            XCTAssertEqual(user.email, "user@example.com")
        }
    }

    func testGetUserByIdNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users/0") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testGetUserByIdInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users/invalid") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    // MARK: - POST /users

    func testCreateUser() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let newUser = User(id: nil, name: "Charlie", email: "charlie@example.com")

        try app.testable().test(.POST, "users", beforeRequest: { req in
            try req.content.encode(newUser)
        }) { response in
            XCTAssertEqual(response.status, .created)
            let user = try response.content.decode(User.self)
            XCTAssertEqual(user.id, 1)
            XCTAssertEqual(user.name, "Charlie")
            XCTAssertEqual(user.email, "charlie@example.com")
        }
    }

    func testCreateUserBadRequestEmptyName() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidUser = User(id: nil, name: "", email: "test@example.com")

        try app.testable().test(.POST, "users", beforeRequest: { req in
            try req.content.encode(invalidUser)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testCreateUserBadRequestEmptyEmail() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidUser = User(id: nil, name: "Test", email: "")

        try app.testable().test(.POST, "users", beforeRequest: { req in
            try req.content.encode(invalidUser)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    // MARK: - PUT /users/:id

    func testUpdateUser() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedUser = User(id: nil, name: "Updated Name", email: "updated@example.com")

        try app.testable().test(.PUT, "users/5", beforeRequest: { req in
            try req.content.encode(updatedUser)
        }) { response in
            XCTAssertEqual(response.status, .ok)
            let user = try response.content.decode(User.self)
            XCTAssertEqual(user.id, 5)
            XCTAssertEqual(user.name, "Updated Name")
            XCTAssertEqual(user.email, "updated@example.com")
        }
    }

    func testUpdateUserNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedUser = User(id: nil, name: "Test", email: "test@example.com")

        try app.testable().test(.PUT, "users/0", beforeRequest: { req in
            try req.content.encode(updatedUser)
        }) { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testUpdateUserBadRequest() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidUser = User(id: nil, name: "", email: "test@example.com")

        try app.testable().test(.PUT, "users/1", beforeRequest: { req in
            try req.content.encode(invalidUser)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testUpdateUserNotFoundInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedUser = User(id: nil, name: "Test", email: "test@example.com")

        try app.testable().test(.PUT, "users/101", beforeRequest: { req in
            try req.content.encode(updatedUser)
        }) { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    // MARK: - DELETE /users/:id

    func testDeleteUser() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "users/1") { response in
            XCTAssertEqual(response.status, .noContent)
        }
    }

    func testDeleteUserNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "users/0") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testDeleteUserNotFoundInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "users/101") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    // MARK: - GET /users/:id/posts

    func testGetUserPosts() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users/1/posts") { response in
            XCTAssertEqual(response.status, .ok)
            let posts = try response.content.decode([Post].self)
            XCTAssertEqual(posts.count, 1)
            XCTAssertEqual(posts[0].userId, 1)
            XCTAssertEqual(posts[0].title, "User Post")
        }
    }

    func testGetUserPostsNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "users/0/posts") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }
}
