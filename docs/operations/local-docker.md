# Local Docker deployment

Status: **Scaffold approved; LOCAL-002 execution attempted and stopped at image pull.**
Decision: LLP-DEC-015. Runner handoff: `handoff/LLP-HOST-005.md`.

## Scope and network boundary

Provider-neutral local scaffold for Docker Desktop + WSL2 and Docker Engine on Linux. Not production; do not expose to LAN or internet. Only Caddy publishes a host port, hard-bound to `127.0.0.1`. PostgreSQL, PowerSync and API publish no host ports.

## Services and explicit image tags

| Service | Image | Purpose |
|---|---|---|
| PostgreSQL | `postgres:18.7-bookworm` | Source and bucket databases |
| PowerSync | `journeyapps/powersync-service:1.32.2-next` | Synthetic sync evaluation; the stable `1.32.2` tag was not found during the 22/12/2026 pull attempt |
| API placeholder | `node:26.15.1-bookworm-slim` | Health only; other routes 501 |
| Caddy | `caddy:2.11.9-alpine` | Local reverse proxy |

These are explicit version/channel tags, not `latest`; they are not registry digests. The PowerSync `1.32.2-next` tag was verified by `docker manifest inspect` for linux/amd64 and linux/arm64 on 22/12/2026. Digest locking remains OPEN pending separately approved image inspection.

## Local URLs and host port

The documented Compose default is **8080**. Compose uses `LOCAL_HTTP_PORT` with a default of `8080`; do not change that default merely to accommodate one host.

On the current Windows/WSL2 machine, the local-only override is **8201**, stored in the ignored file `infra/local/.env` as `LOCAL_HTTP_PORT=8201`. The running Caddy listener is therefore `127.0.0.1:8201`. With the override:
- API placeholder: `http://api.localhost:8201/health`
- PowerSync: `http://sync.localhost:8201`

Without a local override, the documented URLs use port `8080`.

### Choosing a host port on Windows

Windows may reserve/exclude TCP port ranges; attempting to bind one can fail with `WSAEACCES` even when no ordinary listener appears to be using it. Inspect the excluded ranges from an elevated or ordinary PowerShell prompt:

```powershell
netsh interface ipv4 show excludedportrange protocol=tcp
netsh interface ipv6 show excludedportrange protocol=tcp
```

Choose a candidate TCP port outside every applicable excluded range, and check whether it is already listening:

```powershell
Get-NetTCPConnection -State Listen -LocalPort <candidate> -ErrorAction SilentlyContinue
```

An empty result means no matching listener was reported; it does not override an excluded-range reservation. Set the selected value only in the local ignored `infra/local/.env`, for example `LOCAL_HTTP_PORT=8201`. Keep the Compose default at 8080. A future change to the machine's override or to the published port requires its own explicit approval.

The PWA is not in this Compose file. Browser CORS/origin details remain OPEN until the actual web app exists.

## Environment and secrets

The local execution generated `infra/local/.env` successfully; its permissions were verified as mode `600`. This ignored file is machine-local configuration, not a tracked project setting. It currently contains the host-specific port override `LOCAL_HTTP_PORT=8201` in addition to secrets. Preserve it. Do not rerun `bash scripts/create-env.sh`, overwrite it, display secret values, or commit it. If it is missing, stop and request a separately approved recovery procedure; do not regenerate credentials against an existing volume.

## Database initialization

On first initialization, the named PostgreSQL volume receives:
- `llp_app`, owned by `llp_app`;
- `llp_powersync`, owned by `powersync_storage`;
- logical replication role `powersync_source`;
- synthetic-only `llp_test_records` and `powersync` publication.

PostgreSQL runs with `wal_level=logical`. Init scripts run only when the data directory is empty; later changes do not migrate an existing volume. The table/stream is an evaluation fixture, not the V0-008 product schema/sync contract.

## API status

There is no product API implementation. The Node placeholder returns 200 only from `GET /health`, 501 for all other routes, has no DB credentials and performs no writes. V0-008 owns source-evidence persistence, backend synchronization and actual API; V0-007 is content authoring/build pipeline. Replace the placeholder when the approved Fastify API exists.

The configured JWKS endpoint is unresolved until V0-008 supplies a real authentication issuer. Authenticated PowerSync sync is therefore not yet ready; PowerSync startup/health with this placeholder configuration is unverified and must be treated as a stop-and-report condition if it fails.

## Persistent state

Named volumes: `postgres_data`, `caddy_data`, `caddy_config`. Never use `docker compose down -v`, `docker volume prune` or `docker system prune` as routine cleanup.

## Backup and restore

All scripts are Bash for WSL/Linux; there is no PowerShell duplicate:
- Environment: `bash scripts/create-env.sh` (initial setup only; existing .env must be preserved)
- Backup: `bash scripts/backup.sh`
- Health: `bash scripts/healthcheck.sh`
- Restore: `bash scripts/restore.sh --replace-existing backups/<timestamp>`

Backups contain custom-format dumps of both databases in ignored `backups/` with restrictive permissions. They are not encrypted/off-machine. Before real learner data or friend access, approve encrypted off-machine retention. Restore overwrites objects in both databases, requires the flag and typing `RESTORE`, and stops PowerSync/API first. On failure they may remain stopped. Restore is untested. Roles are recreated from .env; dumps use `--no-owner`.

## Portability

Copy this directory and provide a compatible .env on Docker Engine for Linux. Move data through backup/restore, not by copying a live volume. No provider-specific DB/network/storage service.

## Open / unverified

Product API/JWKS issuer; OQ-013 sync protocol and OQ-014 privacy; browser CORS; digest locking; backup encryption/off-machine retention/recovery test; production restart policy, hardening, monitoring, DNS and remote access. Compose configuration passed validation. Image pull stopped because the stable PowerSync `1.32.2` tag did not exist; the `1.32.2-next` manifest was subsequently verified, but has not yet been pulled. No containers, volumes or project network have been created by this attempt.
