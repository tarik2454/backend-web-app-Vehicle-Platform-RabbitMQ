# Vehicle Platform backend roadmap

The [current setup](../README.md#project-structure) keeps two services at
the repository root. The phases below are proposals. Each can wait until the
project needs it.

## Phase 1 — Organize infrastructure

- [ ] Create `infrastructure/` when shared service configuration grows beyond the root Compose file.
- [ ] Move PostgreSQL and RabbitMQ settings into `infrastructure/postgres/` and `infrastructure/rabbitmq/`. Keep migrations with the service that owns each database.
- [ ] Keep `docker compose up --build` as the entry point. Compare resolved Compose configurations before and after the move to verify ports, health checks and existing volume names.

## Phase 2 — Introduce npm workspaces

- [ ] Move the two services into `apps/user-service/` and `apps/vehicle-service/`.
- [ ] Add a private root `package.json` with npm workspaces and a single root `package-lock.json`. Keep each application's manifest and local TypeScript, ESLint and Prettier settings.
- [ ] Update Docker build contexts, Compose mounts, Husky hooks, CI path filters and deployment roots together.
- [ ] Verify a clean install from the repository root and an independent build of each application.

## Phase 3 — Share contracts and configuration

- [ ] Start with `packages/contracts/` for the `USER_CREATED` event shared by the publisher and consumer. Keep runtime validation at the message boundary.
- [ ] Share API types only where clients and services use the same contract. Keep database models private to their service.
- [ ] Extract common rules into `packages/eslint-config/` and `packages/typescript-config/` if maintaining duplicate settings becomes costly. Preserve application-specific overrides.
- [ ] Create `packages/utils/` only for helpers with multiple consumers and identical behavior.
- [ ] Make changes to a shared package trigger checks for every dependent application. A change to the RabbitMQ event contract should check both backend services.

## Phase 4 — Speed up development and CI

- [ ] Measure build and check times before adding a task runner.
- [ ] Evaluate Turborepo if repeated work slows down local development or GitHub Actions.
- [ ] Define task dependencies and cache reproducible build and check outputs. Verify that a change to a shared contract invalidates the relevant caches.
- [ ] Limit builds and deployments to affected applications while retaining independent releases.

## Phase 5 — Expand infrastructure as needed

Choose tools in response to specific operational needs. These items are independent.

| Tool       | When to consider it                                                               |
| ---------- | --------------------------------------------------------------------------------- |
| Nginx      | A self-hosted environment needs a reverse proxy for several services.             |
| Redis      | Measurements show repeated reads where caching would reduce database load.        |
| Prometheus | The team needs metrics such as queue depth, processing failures and API latency.  |
| Grafana    | Developers need dashboards to investigate those metrics across services.          |
| Terraform  | Recreating environments by hand leads to configuration drift.                     |
| Kubernetes | Multiple container replicas require coordinated scheduling, scaling and rollouts. |

[Back to the README](../README.md)
