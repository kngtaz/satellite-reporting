# Podman / Quadlet Production Direction

For production RHEL deployment, prefer Podman with systemd/Quadlet rather than running `podman compose` as the long-term service manager.

Recommended separation:

- PostgreSQL container with persistent named volume
- Rails backend container on an internal network
- nginx/React frontend container exposed through TLS reverse proxy
- LDAP CA certificate injected read-only into the backend container
- secrets delivered via Podman secrets or a secrets manager, not `.env`

The compose file is intentionally optimized for development/POC portability.
