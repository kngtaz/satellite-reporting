# Satellite-Aligned Reporting Framework

A containerized reference application designed to stay structurally close to Red Hat Satellite / Foreman development conventions while remaining an external, independently deployable application.

## Goals

- PostgreSQL-backed data consolidation and reporting
- LDAP authentication against AD or Red Hat IdM/FreeIPA
- React + PatternFly UI aligned with Satellite's visual language
- Rails-style backend structure that can be migrated into a Foreman plugin/engine later
- Open-source PatternFly tables and PatternFly/Victory charts
- Podman or Docker compatible containers

## Architecture

```text
Browser
  |
  v
Frontend (React + PatternFly, nginx)
  | /api
  v
Backend (Ruby on Rails API)
  |
  +---- LDAP/AD/IdM
  |
  v
PostgreSQL
```

## Quick start

1. Copy the example environment file:

```bash
cp .env.example .env
```

2. Edit LDAP settings in `.env`.

3. Build and run:

```bash
podman compose up --build
```

or:

```bash
docker compose up --build
```

4. Open:

```text
http://localhost:8080
```

## Development authentication

Set `AUTH_MODE=development` to use the seeded local user `admin@example.test` with password `ChangeMe123!`.

For production, use `AUTH_MODE=ldap` and configure the LDAP variables.

## Foreman plugin migration notes

The backend intentionally uses conventional Rails locations:

- `app/models`
- `app/controllers`
- `app/services`
- `config/routes.rb`
- `db/migrate`

These can be moved into a Foreman Rails Engine plugin with minimal conceptual changes. The React components are isolated under `frontend/src` so they can later be registered through Foreman's webpack/plugin extension points.

See `FOREMAN_PLUGIN_MIGRATION.md` for a mapping.

## Satellite collectors

The backend now contains an API collection layer under `app/services/satellite/`.

Collected domains:

- Organizations and locations
- Managed hosts and host snapshots
- Content views
- Lifecycle environments
- Errata/CVEs
- OpenSCAP ARF compliance results
- Subscription usage
- Repository synchronization state
- Per-collector audit/status records

Create a `SourceSystem` for each Satellite deployment and assign a short `credential_key`, for example `ENTERPRISE`. Credentials remain outside PostgreSQL and are resolved from environment variables such as `ENTERPRISE_SATELLITE_USERNAME` and `ENTERPRISE_SATELLITE_PASSWORD` (or `ENTERPRISE_SATELLITE_TOKEN`).

Run all enabled sources:

```bash
bundle exec rake satellite:collect
```

Run one source:

```bash
bundle exec rake 'satellite:collect_one[Enterprise Satellite]'
```

The API endpoint constants intentionally remain isolated in each collector because available Satellite plugins and minor versions can affect returned fields. Validate endpoints against `/apidoc/v2.html` on the target Satellite before production use.

## Repository quality gates

This iteration adds GitHub Actions for backend tests/lint, frontend tests/lint/build, and container image builds. Local equivalents are available through the `Makefile`.

```bash
make test
make lint
```

Mock Satellite 6.19 payloads are under `test/fixtures/satellite-6.19/`. The fixtures are sanitized development contracts and should be supplemented with sanitized responses from the exact Satellite minor release/plugin set used by each target enclave.

Architecture and collector-contract documentation is under `docs/`.

### Collector operations API

Authenticated application clients can inspect recent collector execution state:

```http
GET /api/v1/collector_runs
GET /api/v1/collector_runs?source_system_id=1&limit=50
```

A collection cycle can also be started for a configured, enabled source:

```http
POST /api/v1/source_systems/1/collect
```

For production, recurring collection should be moved to a scheduler/job runner rather than relying on synchronous HTTP requests.
