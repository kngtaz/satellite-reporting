# Foreman Plugin Migration Mapping

This application is intentionally separated into domain/backend and React UI layers.

| External application | Foreman plugin destination |
|---|---|
| `backend/app/models/*` | `app/models/<plugin>/*` or plugin namespaced models |
| `backend/app/controllers/api/v1/*` | `app/controllers/api/v2/*` or plugin API controllers |
| `backend/app/services/*` | `app/services/<plugin>/*` |
| `backend/db/migrate/*` | plugin `db/migrate/*` |
| `backend/config/routes.rb` | routes declared by the Rails Engine |
| `frontend/src/components/*` | plugin webpack/React components |
| `frontend/src/pages/*` | plugin route/page registrations |

Recommended plugin name if migrated later:

```text
foreman_enterprise_reporting
```

A future `lib/foreman_enterprise_reporting/engine.rb` would register permissions, menus, settings, and React extension points with Foreman.

Do not copy authentication code into a Foreman plugin. When embedded in Foreman, use Foreman's authenticated `User.current`, RBAC, organizations, and locations instead of maintaining a second login system.
