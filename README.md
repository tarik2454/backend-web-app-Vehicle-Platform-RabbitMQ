# Vehicle Platform backend

The Vehicle Platform dashboard uses two NestJS APIs to manage users and their
vehicles. When you create a user, the user service publishes an event through
RabbitMQ. The vehicle service consumes it and creates a default vehicle in its
own PostgreSQL database.

[Live demo](https://web-app-vehicle-platform-rabbitmq.vercel.app/users) · [Frontend repository](https://github.com/tarik2454/web-app-Vehicle-Platform-RabbitMQ) · [User service](user-service/README.md) · [Vehicle service](vehicle-service/README.md)

> Use synthetic data only in the public demo. Anyone can read and change records,
> and event logs include email addresses.

## Quick start

**Requirements** — Git, Docker with the Compose plugin, and curl for the examples.
Compose provides both databases, RabbitMQ and the APIs. Each API applies its
Drizzle migrations on startup.

```sh
git clone https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ.git
cd backend-web-app-Vehicle-Platform-RabbitMQ
docker compose up --build -d
docker compose ps
```

Once both APIs are listening, these requests return JSON arrays. A fresh database
returns `[]`.

```sh
curl -fsS http://localhost:4001/users
curl -fsS http://localhost:4002/vehicles
```

| Local service | Address                                                                                            |
| ------------- | -------------------------------------------------------------------------------------------------- |
| User API      | [localhost:4001/users](http://localhost:4001/users)                                                |
| Vehicle API   | [localhost:4002/vehicles](http://localhost:4002/vehicles)                                          |
| RabbitMQ      | AMQP on `localhost:5672` · [Management UI](http://localhost:15672) (local login `guest` / `guest`) |
| PostgreSQL    | `users_db` on `localhost:5432` · `vehicles_db` on `localhost:5434`                                 |

Follow startup with `docker compose logs -f`. Run `docker compose down` to
stop the stack and keep both databases. Adding `-v` deletes the database volumes.

## Usage

### Follow a user creation event

Before the first request, check `docker compose logs vehicle-service` for the
`user.created` subscription. In the [RabbitMQ management UI](http://localhost:15672),
the `vehicle.user.created` queue should have an active consumer.

```sh
curl -fsS -X POST http://localhost:4001/users \
  -H 'Content-Type: application/json' \
  -d '{"name":"Alex Morgan","email":"alex.morgan@example.com"}'

curl -fsS http://localhost:4002/vehicles
```

1. The user service saves Alex in `users_db` and publishes `USER_CREATED` to the
   `user.events` exchange with the routing key `user.created`.
2. RabbitMQ routes the message to `vehicle.user.created`.
3. The vehicle service inserts a vehicle in `vehicles_db` and acknowledges the
   message. Find the vehicle whose `userId` matches the returned user `id`.
   Both `make` and `model` should be `Unknown`.

The insert happens asynchronously. If the vehicle is missing, repeat the GET
request. Use a new email address for each new user.

### Run the applications outside Docker

Use Node.js 22.22.1 or later in the 22.x series and npm for local development.
The local Git hooks use `lint-staged`, which requires at least Node.js 22.22.1.
If the full stack is running, stop it with `docker compose down` first. From
the repository root, start the databases and broker.

```sh
docker compose up -d --wait postgres_users postgres_vehicles rabbitmq
```

Open two terminals. Run the following in `vehicle-service/` first, then in
`user-service/`. The copy command preserves an existing `.env`. Check that the
database and broker point to your local stack before applying migrations.
Export the settings so they are available when the modules load.

```sh
cp -n .env.example .env
npm ci
set -a
. ./.env
set +a
npx drizzle-kit migrate
npm run dev
```

See the [user settings](user-service/.env.example) and
[vehicle settings](vehicle-service/.env.example) for ports, connection strings
and routing options. Keep local credentials out of Git.

## Checks

From the repository root, run the same checks as CI for both services.

```sh
for service in user-service vehicle-service; do
  (
    cd "$service" &&
    npm ci &&
    npx prettier --check "src/**/*.ts" &&
    npx eslint "{src,apps,libs,test}/**/*.ts" &&
    npm run build
  ) || break
done
```

There are no automated test suites yet. Use the
[event walkthrough](#follow-a-user-creation-event) for a manual integration check.
The [pre-commit hook](.husky/pre-commit) runs `lint-staged` and a build for each
service selected by the [change detector](scripts/changed-apps.sh).

## Project structure

| Path                                               | Responsibility                                           |
| -------------------------------------------------- | -------------------------------------------------------- |
| [user-service/](user-service/README.md)            | User API, user migrations and RabbitMQ publisher         |
| [vehicle-service/](vehicle-service/README.md)      | Vehicle API, vehicle migrations and RabbitMQ consumer    |
| [docker-compose.yml](docker-compose.yml)           | Local services, databases, broker and persistent volumes |
| [scripts/changed-apps.sh](scripts/changed-apps.sh) | Service selection for pre-commit and PR checks           |

Each service owns its package manifest, lockfile, Dockerfile and development
tools. Run npm commands from the corresponding service directory.

## Deployment

The [user CI](.github/workflows/ci-user-service.yml) and
[vehicle CI](.github/workflows/ci-vehicle-service.yml) workflows report both
required statuses on pull requests into `stage` or `prod`. Each compares the
proposed merge with the target branch. Only affected services install Node.js
and dependencies, run Prettier and ESLint, and build.

A service directory or its own CI workflow selects that service. Changes to
`.husky/`, `scripts/changed-apps.sh` or `.github/workflows/cd.yml` select both.
A root README change alone skips both builds. Pushes to `stage` use the same
path filters. A manual run always checks the selected service.

On a push to `prod`, [CD](.github/workflows/cd.yml) checks each changed service
and deploys it independently to Railway. Changes inside a service directory
include its README. Root documentation changes alone skip both deployments.
See the [deployment guide](docs/DEPLOYMENT.md) for private RabbitMQ and the two
Neon databases.

## Documentation and support

- [Delivery limitations](docs/DEPLOYMENT.md#delivery-limitations) explain when an event can be lost or processed twice.
- [Roadmap](docs/ROADMAP.md) covers planned improvements.
- [Report an issue](https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ/issues) with reproduction steps and logs stripped of credentials and personal information.
