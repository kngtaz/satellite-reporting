# Data Model

| Model | Purpose | Historical? |
|---|---|---|
| `SourceSystem` | A Satellite deployment / reporting source | Current |
| `Organization` | Satellite organizations | Current |
| `Location` | Satellite locations | Current |
| `ManagedHost` | Latest normalized host state | Current |
| `HostSnapshot` | Point-in-time host state | Yes |
| `ContentView` | Content View metadata | Current |
| `LifecycleEnvironment` | Lifecycle paths/environments | Current |
| `Erratum` | Advisory/errata inventory and applicability | Current |
| `ComplianceResult` | OpenSCAP/ARF result summaries | Current-by-report |
| `SubscriptionUsage` | Subscription/pool consumption data | Current |
| `RepositorySyncStatus` | Repository sync health | Current |
| `CollectorRun` | Per-collector execution status and counts | Yes |

## Raw payload strategy

Most Satellite-derived models contain `raw_data jsonb`. Normalized columns are used for common filters and reports; raw data preserves source attributes that may become important later without requiring immediate schema expansion.
