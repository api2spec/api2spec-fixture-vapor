FROM swift:5.9-jammy as build

WORKDIR /app
COPY Package.swift ./
RUN swift package resolve

COPY . .
RUN swift build -c release

FROM swift:5.9-jammy-slim
WORKDIR /app
COPY --from=build /app/.build/release/App ./

EXPOSE 8080
ENTRYPOINT ["./App", "serve", "--hostname", "0.0.0.0", "--port", "8080"]
