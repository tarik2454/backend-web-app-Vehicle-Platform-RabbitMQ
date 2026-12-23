# Vehicle Platform user service

This NestJS API manages users for the Vehicle Platform dashboard. It stores
users in `users_db` and publishes a RabbitMQ event after each successful insert.
The [vehicle service](../vehicle-service/README.md) uses that event to create
the user's first vehicle.

## Quick start

**Requirements** — Docker with the Compose plugin and curl. From the
[backend repository root](../README.md#quick-start), start both APIs so the
vehicle service can receive the first event.

```sh
docker compose up --build -d
docker compose logs vehicle-service
curl -fsS http://localhost:4001/users
```

Wait for the `user.created` subscription before creating a user. The GET request
returns a JSON array, initially `[]` on an empty database. For development with
`npm run dev`, follow the [local Node.js setup](../README.md#run-the-applications-outside-docker)
and check the [environment example](.env.example).

## Usage

Create a user with a unique email address. The optional name must contain at
least two characters when supplied.

```sh
curl -fsS -X POST http://localhost:4001/users \
  -H 'Content-Type: application/json' \
  -d '{"email":"sam.lee@example.com","name":"Sam Lee"}'
```

The response includes `id`, `email`, `name` and `createdAt`. The publisher sends
the new user's ID and email to the `user.events` exchange under `user.created`.
For example, a user with ID 42 produces this message.

```json
{
  "type": "USER_CREATED",
  "data": { "id": 42, "email": "sam.lee@example.com" }
}
```

Use `GET /users/:id` to read a user, `PUT /users/:id` to update their name or
email and `DELETE /users/:id` to remove them. Only creation publishes this event.

## Checks

From `user-service/` with Node.js 22.22.1 or later and npm, run the
[user CI](../.github/workflows/ci-user-service.yml) checks.

```sh
npm ci
npx prettier --check "src/**/*.ts"
npx eslint "{src,apps,libs,test}/**/*.ts"
npm run build
```

For a manual check, follow the [event walkthrough](../README.md#follow-a-user-creation-event).
A saved user alone does not confirm delivery. Look for a vehicle with the matching `userId`.

## Project structure

| Path                                             | Responsibility                                    |
| ------------------------------------------------ | ------------------------------------------------- |
| [src/user/](src/user/)                           | HTTP routes, input validation and user operations |
| [src/db/schema.ts](src/db/schema.ts)             | User table and unique email constraint            |
| [drizzle/](drizzle/)                             | Database migrations                               |
| [src/rabbit/producer.ts](src/rabbit/producer.ts) | Event payload and RabbitMQ publication            |

## Deployment

The [CD workflow](../.github/workflows/cd.yml) deploys changes in `user-service/`
to Railway from `prod` after CI passes. The [entrypoint](entrypoint.sh) applies
migrations before starting the API. See the [Railway setup](../docs/DEPLOYMENT.md#railway).

## Documentation and support

[Delivery limitations](../docs/DEPLOYMENT.md#delivery-limitations) · [Roadmap](../docs/ROADMAP.md) · [Report an issue](https://github.com/tarik2454/backend-web-app-Vehicle-Platform-RabbitMQ/issues)
