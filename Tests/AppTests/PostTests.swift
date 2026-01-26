import XCTVapor
@testable import App

final class PostTests: XCTestCase {
    // MARK: - GET /posts

    func testGetPosts() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "posts") { response in
            XCTAssertEqual(response.status, .ok)
            let posts = try response.content.decode([Post].self)
            XCTAssertEqual(posts.count, 2)
            XCTAssertEqual(posts[0].title, "First Post")
            XCTAssertEqual(posts[1].title, "Second Post")
        }
    }

    // MARK: - GET /posts/:id

    func testGetPostById() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "posts/1") { response in
            XCTAssertEqual(response.status, .ok)
            let post = try response.content.decode(Post.self)
            XCTAssertEqual(post.id, 1)
            XCTAssertEqual(post.title, "Sample Post")
            XCTAssertEqual(post.body, "Post body")
        }
    }

    func testGetPostByIdNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "posts/0") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testGetPostByIdInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.GET, "posts/invalid") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    // MARK: - POST /posts

    func testCreatePost() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let newPost = Post(id: nil, userId: 1, title: "New Post", body: "New content")

        try app.testable().test(.POST, "posts", beforeRequest: { req in
            try req.content.encode(newPost)
        }) { response in
            XCTAssertEqual(response.status, .created)
            let post = try response.content.decode(Post.self)
            XCTAssertEqual(post.id, 1)
            XCTAssertEqual(post.userId, 1)
            XCTAssertEqual(post.title, "New Post")
            XCTAssertEqual(post.body, "New content")
        }
    }

    func testCreatePostBadRequestEmptyTitle() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 1, title: "", body: "Content")

        try app.testable().test(.POST, "posts", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testCreatePostBadRequestEmptyBody() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 1, title: "Title", body: "")

        try app.testable().test(.POST, "posts", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testCreatePostBadRequestInvalidUserId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 101, title: "Title", body: "Content")

        try app.testable().test(.POST, "posts", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testCreatePostBadRequestZeroUserId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 0, title: "Title", body: "Content")

        try app.testable().test(.POST, "posts", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    // MARK: - PUT /posts/:id

    func testUpdatePost() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedPost = Post(id: nil, userId: 1, title: "Updated Title", body: "Updated content")

        try app.testable().test(.PUT, "posts/5", beforeRequest: { req in
            try req.content.encode(updatedPost)
        }) { response in
            XCTAssertEqual(response.status, .ok)
            let post = try response.content.decode(Post.self)
            XCTAssertEqual(post.id, 5)
            XCTAssertEqual(post.userId, 1)
            XCTAssertEqual(post.title, "Updated Title")
            XCTAssertEqual(post.body, "Updated content")
        }
    }

    func testUpdatePostNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedPost = Post(id: nil, userId: 1, title: "Test", body: "Test body")

        try app.testable().test(.PUT, "posts/0", beforeRequest: { req in
            try req.content.encode(updatedPost)
        }) { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testUpdatePostNotFoundInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let updatedPost = Post(id: nil, userId: 1, title: "Test", body: "Test body")

        try app.testable().test(.PUT, "posts/101", beforeRequest: { req in
            try req.content.encode(updatedPost)
        }) { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testUpdatePostBadRequestEmptyTitle() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 1, title: "", body: "Content")

        try app.testable().test(.PUT, "posts/1", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testUpdatePostBadRequestEmptyBody() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 1, title: "Title", body: "")

        try app.testable().test(.PUT, "posts/1", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    func testUpdatePostBadRequestInvalidUserId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        let invalidPost = Post(id: nil, userId: 101, title: "Title", body: "Content")

        try app.testable().test(.PUT, "posts/1", beforeRequest: { req in
            try req.content.encode(invalidPost)
        }) { response in
            XCTAssertEqual(response.status, .badRequest)
        }
    }

    // MARK: - DELETE /posts/:id

    func testDeletePost() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "posts/1") { response in
            XCTAssertEqual(response.status, .noContent)
        }
    }

    func testDeletePostNotFound() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "posts/0") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }

    func testDeletePostNotFoundInvalidId() throws {
        let app = Application(.testing)
        try configure(app)
        defer { app.shutdown() }

        try app.testable().test(.DELETE, "posts/101") { response in
            XCTAssertEqual(response.status, .notFound)
        }
    }
}
