# Vehicle Platform vehicle service

This NestJS API manages vehicles for the Vehicle Platform dashboard. It stores
records in `vehicles_db` and listens for new users through RabbitMQ. Each
processed `USER_CREATED` event creates a default vehicle linked by `userId`.

## Quick start

**Requirements** — Docker with the Compose plugin and curl. From the
[backend repository root](../README.md#quick-start), start the vehicle API,
its PostgreSQL database and RabbitMQ.

```sh
docker compose up --build -d vehicle-service
docker compose logs vehicle-service
curl -fsS http://localhost:4002/vehicles
```

The API returns a JSON array, initially `[]` on an empty database. Check the
logs for the `user.created` subscription before starting the user flow.
For `npm run dev`, see the [local Node.js setup](../README.md#run-the-applications-outside-docker)
and the [environment example](.env.example).

## Usage

If you started only the vehicle service, run `docker compose up --build -d user-service`
from the repository root and wait for port 4001 to respond. Create a user through
the [user API](../user-service/README.md#usage), then list vehicles.

```sh
curl -fsS http://localhost:4002/vehicles
```

Find the record whose `userId` matches the new user's `id`. The consumer sets
`make` and `model` to `Unknown`. If the record has not appeared yet, repeat the
GET request. Use the vehicle's own `id` to update it. Enter that ID when prompted.

```sh
printf 'Vehicle ID? '
read -r vehicle_id
curl -fsS -X PUT "http://localhost:4002/vehicles/${vehicle_id}" \
  -H 'Content-Type: application/json' \
  -d '{"make":"Toyota","model":"Corolla","year":2020}'
```

Use `GET /vehicles/:id` to read one vehicle and `DELETE /vehicles/:id` to
remove it. To add another vehicle with `POST /vehicles`, supply a numeric
`userId` and both `make` and `model`.

## Checks

From `vehicle-service/` with Node.js 22.22.1 or later and npm, run the
[vehicle CI](../.github/workflows/ci-vehicle-service.yml) checks.

```sh
npm ci
npx prettier --check "src/**/*.ts"
npx eslint "{src,apps,libs,test}/**/*.ts"
npm run build
```

For a manual check, follow the [event walkthrough](../README.md#follow-a-user-creation-event).
In `docker compose logs vehicle-service`, look for the vehicle insert followed
by the acknowledgement on the `vehicle.user.created` queue.

## Project structure

| Path                                             | Responsibility                                                        |
| ------------------------------------------------ | --------------------------------------------------------------------- |
| [src/vehicle/](src/vehicle/)                     | HTTP routes, input validation and vehicle operations                  |
| [src/db/schema.ts](src/db/schema.ts)             | Vehicle table and user ID field                                       |
| [drizzle/](drizzle/)                             | Database migrations                                                   |
| [src/rabbit/consumer.ts](src/rabbit/consumer.ts) | Queue binding, event validation, vehicle creation and acknowledgement |

## Deployment

The [CD workflow](../.github/workflows/cd.yml) deploys changes in `vehicle-service/`
to Railway from `prod` after CI passes. The [entrypoint](entrypoint.sh) applies
migrations before starting the API. See the [Railway setup](../docs/DEPLOYMENT.md#railway).

## Documentation and support

[Delivery limitations](../docs/DEPLOYMENT.md#delivery-limitations) · [Roadmap](../docs/ROADMAP.md) · [Report an issue](https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ/issues)
