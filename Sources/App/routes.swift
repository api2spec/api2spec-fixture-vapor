import Vapor

func routes(_ app: Application) throws {
    // Health routes
    app.get("health") { req -> HealthStatus in
        HealthStatus(status: "ok", version: "0.1.0")
    }

    app.get("health", "ready") { req -> HealthStatus in
        HealthStatus(status: "ready", version: "0.1.0")
    }

    // User routes
    app.get("users") { req -> [User] in
        [
            User(id: 1, name: "Alice", email: "alice@example.com"),
            User(id: 2, name: "Bob", email: "bob@example.com")
        ]
    }

    app.get("users", ":id") { req -> User in
        guard let id = req.parameters.get("id", as: Int.self), id > 0 else {
            throw Abort(.notFound)
        }
        return User(id: id, name: "Sample User", email: "user@example.com")
    }

    app.post("users") { req -> Response in
        let user = try req.content.decode(User.self)
        guard !user.name.isEmpty, !user.email.isEmpty else {
            throw Abort(.badRequest, reason: "Name and email are required")
        }
        var newUser = user
        newUser.id = 1
        let response = Response(status: .created)
        try response.content.encode(newUser)
        return response
    }

    app.put("users", ":id") { req -> User in
        guard let id = req.parameters.get("id", as: Int.self), id > 0, id <= 100 else {
            throw Abort(.notFound)
        }
        let user = try req.content.decode(User.self)
        guard !user.name.isEmpty, !user.email.isEmpty else {
            throw Abort(.badRequest, reason: "Name and email are required")
        }
        var updatedUser = user
        updatedUser.id = id
        return updatedUser
    }

    app.delete("users", ":id") { req -> HTTPStatus in
        guard let id = req.parameters.get("id", as: Int.self), id > 0, id <= 100 else {
            throw Abort(.notFound)
        }
        return .noContent
    }

    app.get("users", ":id", "posts") { req -> [Post] in
        guard let id = req.parameters.get("id", as: Int.self), id > 0 else {
            throw Abort(.notFound)
        }
        return [Post(id: 1, userId: id, title: "User Post", body: "Content")]
    }

    // Post routes
    app.get("posts") { req -> [Post] in
        [
            Post(id: 1, userId: 1, title: "First Post", body: "Hello world"),
            Post(id: 2, userId: 1, title: "Second Post", body: "Another post")
        ]
    }

    app.get("posts", ":id") { req -> Post in
        guard let id = req.parameters.get("id", as: Int.self), id > 0 else {
            throw Abort(.notFound)
        }
        return Post(id: id, userId: 1, title: "Sample Post", body: "Post body")
    }

    app.post("posts") { req -> Response in
        let post = try req.content.decode(Post.self)
        guard !post.title.isEmpty, !post.body.isEmpty else {
            throw Abort(.badRequest, reason: "Title and body are required")
        }
        // Validate userId exists (id must be between 1 and 100)
        guard post.userId > 0, post.userId <= 100 else {
            throw Abort(.badRequest, reason: "Invalid userId")
        }
        var newPost = post
        newPost.id = 1
        let response = Response(status: .created)
        try response.content.encode(newPost)
        return response
    }

    app.put("posts", ":id") { req -> Post in
        guard let id = req.parameters.get("id", as: Int.self), id > 0, id <= 100 else {
            throw Abort(.notFound)
        }
        let post = try req.content.decode(Post.self)
        guard !post.title.isEmpty, !post.body.isEmpty else {
            throw Abort(.badRequest, reason: "Title and body are required")
        }
        // Validate userId exists (id must be between 1 and 100)
        guard post.userId > 0, post.userId <= 100 else {
            throw Abort(.badRequest, reason: "Invalid userId")
        }
        var updatedPost = post
        updatedPost.id = id
        return updatedPost
    }

    app.delete("posts", ":id") { req -> HTTPStatus in
        guard let id = req.parameters.get("id", as: Int.self), id > 0, id <= 100 else {
            throw Abort(.notFound)
        }
        return .noContent
    }
}
