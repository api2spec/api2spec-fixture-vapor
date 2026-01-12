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

let app = try Application(.detect())
defer { app.shutdown() }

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
    let id = req.parameters.get("id", as: Int.self) ?? 0
    return User(id: id, name: "Sample User", email: "user@example.com")
}

app.post("users") { req -> Response in
    var user = try req.content.decode(User.self)
    user.id = 1
    let response = Response(status: .created)
    try response.content.encode(user)
    return response
}

app.put("users", ":id") { req -> User in
    let id = req.parameters.get("id", as: Int.self) ?? 0
    var user = try req.content.decode(User.self)
    user.id = id
    return user
}

app.delete("users", ":id") { req -> HTTPStatus in
    .noContent
}

app.get("users", ":userId", "posts") { req -> [Post] in
    let userId = req.parameters.get("userId", as: Int.self) ?? 0
    return [Post(id: 1, userId: userId, title: "User Post", body: "Content")]
}

// Post routes
app.get("posts") { req -> [Post] in
    [
        Post(id: 1, userId: 1, title: "First Post", body: "Hello world"),
        Post(id: 2, userId: 1, title: "Second Post", body: "Another post")
    ]
}

app.get("posts", ":id") { req -> Post in
    let id = req.parameters.get("id", as: Int.self) ?? 0
    return Post(id: id, userId: 1, title: "Sample Post", body: "Post body")
}

app.post("posts") { req -> Response in
    var post = try req.content.decode(Post.self)
    post.id = 1
    let response = Response(status: .created)
    try response.content.encode(post)
    return response
}

app.http.server.configuration.port = 8080
try app.run()
