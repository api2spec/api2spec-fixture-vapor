# api2spec-fixture-vapor

A Vapor (Swift) API fixture for testing api2spec framework detection and route extraction.

## Endpoints

### Health
- `GET /health` - Health check
- `GET /health/ready` - Readiness check

### Users
- `GET /users` - List all users
- `GET /users/:id` - Get user by ID
- `POST /users` - Create a new user
- `PUT /users/:id` - Update a user
- `DELETE /users/:id` - Delete a user
- `GET /users/:userId/posts` - Get posts by user

### Posts
- `GET /posts` - List all posts
- `GET /posts/:id` - Get post by ID
- `POST /posts` - Create a new post

## Development with Docker

### Running the production build

```bash
docker compose up app
```

This builds and runs the optimized release binary. The API will be available at http://localhost:8080.

### Interactive development

Start a development shell with Swift tools:

```bash
docker compose run --rm dev
```

Inside the container, you can:

```bash
# Resolve dependencies
swift package resolve

# Build the project
swift build

# Run the application
swift run App serve --hostname 0.0.0.0 --port 8080

# Run in release mode
swift build -c release
.build/release/App serve --hostname 0.0.0.0 --port 8080
```

### Rebuilding after changes

```bash
docker compose build app
docker compose up app
```

## Local Development (macOS)

If you have Swift installed locally:

```bash
# Resolve dependencies
swift package resolve

# Build and run
swift run App serve --hostname 0.0.0.0 --port 8080
```

## Testing the API

```bash
# Health check
curl http://localhost:8080/health

# List users
curl http://localhost:8080/users

# Get user by ID
curl http://localhost:8080/users/1

# Create user
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"name": "Test User", "email": "test@example.com"}'

# List posts
curl http://localhost:8080/posts

# Get user's posts
curl http://localhost:8080/users/1/posts
```
