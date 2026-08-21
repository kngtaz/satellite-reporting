# Satellite Reporting Architecture

## Purpose

This application consolidates inventory, lifecycle, content, errata, compliance, subscription, and repository-sync telemetry from one or more Red Hat Satellite deployments into a reporting database. Satellite remains the system of record; this application stores normalized current state plus selected historical snapshots for reporting and trend analysis.

## Logical flow

```text
Satellite 6.19 instances
        |
        | HTTPS REST APIs
        v
Satellite::ApiClient
        |
        v
Independent collectors
        |
        +--> normalized current-state tables
        +--> host_snapshots (historical point-in-time data)
        +--> collector_runs (collection audit/health)
        |
        v
PostgreSQL
        |
        v
Rails reporting API
        |
        v
React + PatternFly web UI
```

## Design principles

1. **Do not modify Satellite.** Read data through documented APIs wherever possible.
2. **Collector isolation.** A failure in one telemetry domain does not invalidate successful collection from the others.
3. **Source attribution.** Every normalized object is associated with its originating `SourceSystem`.
4. **Preserve raw payloads.** `raw_data` JSONB fields allow reprocessing when the reporting model evolves.
5. **Keep business logic in services.** Models, services, and migrations can later move into a Foreman Rails Engine with less restructuring.
6. **Keep credentials outside PostgreSQL.** `SourceSystem#credentials_prefix` maps each Satellite to environment-provided credentials.
7. **Historical data is intentional.** Host snapshots enable compliance, patching, OS adoption, and inventory trend reporting.

## Container responsibilities

### frontend

* nginx
* compiled React application
* PatternFly components
* proxies `/api/` and `/healthz` to Rails

### backend

* Rails
* Satellite API clients and collectors
* report/consolidation APIs
* LDAP authentication
* database migration at startup

### db

* PostgreSQL 16
* normalized reporting tables
* JSONB raw source payloads

## Future production components

The framework intentionally leaves these as follow-on deployment choices:

* external secret management
* enterprise TLS termination/reverse proxy
* job scheduler or queue for recurring collection
* high-availability PostgreSQL
* observability/export to Prometheus-compatible tooling
* disconnected container registry and dependency mirroring
