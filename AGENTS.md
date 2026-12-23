# Repository Instructions

## Development

Run repository-level commands from the repository root.

- Start the complete project: `docker compose up --build`.
- Start it in the background: `docker compose up --build -d`.
- Follow all container logs: `docker compose logs -f`.
- Stop the project: `docker compose down`.

After startup, the user API is available at `http://localhost:4001`, the vehicle API at `http://localhost:4002`, and
RabbitMQ management at `http://localhost:15672`.

## Individual Applications

- User service: `cd user-service && npm run dev`.
- Vehicle service: `cd vehicle-service && npm run dev`.

Prefer Docker Compose for the complete system. Running a backend service by
itself requires its PostgreSQL database, RabbitMQ, and environment variables to
be available separately.
