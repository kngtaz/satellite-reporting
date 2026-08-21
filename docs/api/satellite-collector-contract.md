# Satellite Collector Contract

The collector layer assumes paginated JSON responses containing a `results` array and standard Foreman/Katello pagination fields (`total`, `subtotal`, `page`, `per_page`).

## Initial endpoint map

| Collector | Candidate endpoint | Notes |
|---|---|---|
| Organizations | `/api/organizations` | Foreman core |
| Locations | `/api/locations` | Foreman core |
| Hosts | `/api/hosts` | Foreman core; content-related fields may vary by installed plugins/API representation |
| Content Views | `/katello/api/content_views` | Katello |
| Lifecycle Environments | `/katello/api/environments` | Katello |
| Errata | `/katello/api/errata` | Katello |
| Compliance | `/api/compliance/arf_reports` | Requires OpenSCAP/foreman_scap functionality; validate on target Satellite |
| Subscriptions | `/katello/api/subscriptions` | Katello; returned consumption fields can vary by version/configuration |
| Repository Sync | `/katello/api/repositories` | Katello; normalize last-sync fields defensively |

## Validation before production

For every target Satellite build:

1. Query the instance's own API documentation and sample responses.
2. Capture sanitized representative responses.
3. Replace or extend `test/fixtures/satellite-6.19` with those response shapes.
4. Run collector tests before enabling collection against the enclave.
5. Add a fixture whenever a response-shape edge case causes a collector change.

The included fixtures are development contracts, not authoritative exports from a specific production Satellite.
