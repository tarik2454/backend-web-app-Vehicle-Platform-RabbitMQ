# Vehicle Platform backend

Two NestJS services coordinate through RabbitMQ while
each owns a separate PostgreSQL database. Creating a user triggers the creation of a
first vehicle without a direct HTTP call between the services.

[Frontend repository](https://github.com/tarik2454/web-app-Vehicle-Platform-RabbitMQ) · [Quick start](#quick-start) · [Usage](#usage) · [Checks](#checks) · [Roadmap](docs/ROADMAP.md)

## Quick start

**Requirements** — Git and Docker with the Compose plugin. The backend runs
in containers and needs no local Node.js installation or additional environment files.

```sh
git clone https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ.git
cd backend-web-app-Vehicle-Platform-RabbitMQ
docker compose up --build -d
docker compose ps
```

The first
start can take a few minutes while the images build and the services apply their
Drizzle migrations. The following requests should each return a JSON array,
initially `[]` on empty databases.

```sh
curl -fsS http://localhost:4001/users
curl -fsS http://localhost:4002/vehicles
```

| Component         | Local address                                                                                      |
| ----------------- | -------------------------------------------------------------------------------------------------- |
| User API          | [localhost:4001/users](http://localhost:4001/users)                                                |
| Vehicle API       | [localhost:4002/vehicles](http://localhost:4002/vehicles)                                          |
| RabbitMQ          | AMQP on `localhost:5672` · [Management UI](http://localhost:15672) (local login `guest` / `guest`) |
| PostgreSQL        | `users_db` on `localhost:5432` · `vehicles_db` on `localhost:5434`                                 |

Run `docker compose logs -f` to follow startup. To stop the stack and keep both
databases, run `docker compose down`. Adding `-v` deletes the database volumes.

## Usage

### Follow a user creation event

Wait for the vehicle service to start listening on `user.created` before sending
the first request. Check `docker compose logs vehicle-service` or look for the
`vehicle.user.created` queue and an active consumer in the RabbitMQ management UI.

```sh
curl -fsS -X POST http://localhost:4001/users \
  -H 'Content-Type: application/json' \
  -d '{"name":"Alex Morgan","email":"alex.morgan@example.com"}'

curl -fsS http://localhost:4002/vehicles
```

1. The user service saves Alex in `users_db` and publishes `USER_CREATED` to the
   `user.events` exchange with the routing key `user.created`.
2. RabbitMQ routes the message to `vehicle.user.created`.
3. The vehicle service inserts a vehicle into `vehicles_db` and acknowledges the
   message. Look for a `userId` matching Alex's returned `id`, with `Unknown` as
   both make and model.

The two writes are asynchronous. If the vehicle is missing from the first
response, repeat the **GET** request. Use a different email for another run.

### Run the applications outside Docker

For local development with Node.js 22 and npm, start only the databases and broker
from the repository root. Stop the full stack first if it is already running.

```sh
docker compose up -d --wait postgres_users postgres_vehicles rabbitmq
```

Create the two local files below using the development credentials from
[docker-compose.yml](docker-compose.yml). Keep them out of Git.

**`user-service/.env`**

```dotenv
USER_SERVICE_PORT=4001
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/users_db
RABBIT_URL=amqp://guest:guest@localhost:5672
RABBITMQ_EXCHANGE=user.events
```

**`vehicle-service/.env`**

```dotenv
VEHICLE_SERVICE_PORT=4002
DATABASE_URL=postgresql://postgres:postgres@localhost:5434/vehicles_db
RABBIT_URL=amqp://guest:guest@localhost:5672
RABBITMQ_EXCHANGE=user.events
RABBIT_QUEUE=vehicle.user.created
```

Use a separate terminal for each backend. Run the following commands in
`vehicle-service/` and then in `user-service/`. Export the settings before
startup so they are available when the database and RabbitMQ modules load.

```sh
npm ci
set -a
. ./.env
set +a
npx drizzle-kit migrate
npm run dev
```

## Checks

Run these commands from the repository root after installing dependencies with
`npm ci` in each application directory.

```sh
for service in user-service vehicle-service; do
  (
    cd "$service" &&
    npx prettier --check "src/**/*.ts" &&
    npx eslint "{src,apps,libs,test}/**/*.ts" &&
    npm run build
  ) || break
done
```

The [pre-commit hook](.husky/pre-commit) selects applications from staged
changes. Each selected application runs `lint-staged`, followed by a build.

The [GitHub Actions workflows](.github/workflows) check both services on pull requests
and affected services on pushes to `stage`. Each application also supports manual checks. On a
push to `prod`, only applications with changes in their own directories run
CI and deploy after passing their checks. See the
[release workflow](docs/DEPLOYMENT.md#automatic-releases).

Use the [event walkthrough](#follow-a-user-creation-event) for a manual integration check.

## Project structure

| Path                                     | Responsibility                                               |
| ---------------------------------------- | ------------------------------------------------------------ |
| [user-service/](user-service/)           | User API, user migrations and RabbitMQ publisher             |
| [vehicle-service/](vehicle-service/)     | Vehicle API, vehicle migrations and RabbitMQ consumer        |
| [docker-compose.yml](docker-compose.yml) | Local applications, databases, broker and persistent volumes |
| [scripts/](scripts/)                     | Selection of applications for local checks                   |

Each application has its own `package.json`, lockfile, Dockerfile, TypeScript,
ESLint and Prettier configuration. Run npm commands inside the relevant application.

## Deployment

[Open the demo](https://web-app-vehicle-platform-rabbitmq.vercel.app/users).
Use synthetic data only. The demo APIs allow public reads and writes.

The [deployment guide](docs/DEPLOYMENT.md) covers both Railway APIs, private RabbitMQ and separate Neon databases. Review the
[delivery limitations](docs/DEPLOYMENT.md#delivery-limitations) before retrying a request.

## Documentation and support

- [Roadmap](docs/ROADMAP.md) covers proposed changes and when to introduce them.
- [GitHub Issues](https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ/issues) is the place to report bugs. Include reproduction steps and relevant logs with credentials removed.
