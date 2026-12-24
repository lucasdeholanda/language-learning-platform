# LLP-PHASEC-C0-READONLY-001 — Read-only Readiness Inventory

**Status:** Draft for Lucas approval. **NOT AUTHORIZED TO RUN.**  
**Project:** `language-learning-platform`  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Branch context:** `design/v0-plan-revision-2`  
**Plan:** `handoff/LLP-POWERSYNC-LOCAL-002-PLAN.md` (Phase C plan; decisions C-D1 through C-D8 accepted)  
**Runner:** Claude (runner only)  
**Execution mode:** Read-only inspection; no remediation.

---

## 1. Objective

Establish the actual state of the existing local LLP Docker/PowerSync environment before any Phase C implementation or synchronization test is designed for execution.

C0 is an inventory, not a diagnostic repair task. It must not change the machine, repository checkout, browser state, containers, networks, volumes, databases, configuration, credentials, or running services.

**Expected result:** a factual inventory report with exact commands, exit codes, observations, and any blockers. Claude must not make the overall Phase C architectural or acceptance ruling; that remains GPT's responsibility.

## 2. Authority and hard boundary

Lucas accepted the eight Phase C planning defaults (C-D1 through C-D8). That accepted decisions only. It did not authorize execution.

This task itself is still a draft until Lucas explicitly approves this exact task. Even after approval, its authority is limited to the read-only operations listed here.

### Explicitly prohibited

- No container/service start, stop, restart, recreate, pause, unpause, pull, build, or removal.
- No `docker compose up`, `down`, `restart`, `pull`, `build`, `exec` except the single read-only PostgreSQL query specified in Section 6, or any command that runs an initialization/migration script.
- No package installation, update, download, or image pull.
- No PowerSync HTTP/API requests, SDK initialization, WebSocket connection, or `connect()`.
- No database writes, schema changes, migrations, fixture inserts, or source-record reads.
- No edits to tracked or untracked files, `.env`, Docker configuration, browser data, or shell/profile settings.
- No credential regeneration, secret display, or copying secrets into reports.
- No port, firewall, proxy, DNS, or routing changes.
- No Git commands or operations (including status, fetch, checkout, pull, commit, push, PR, merge, or CI).
- No cleanup, backups, volume exports, pruning, or removal of scratch data.
- No troubleshooting beyond the exact checks below. Do not independently retry a failed check using a different method.

If a requested observation cannot be obtained with the allowed command, report it as unavailable and stop that section. Do not improvise.

## 3. Execution location and preflight

Use the existing local WSL Ubuntu environment and existing repository checkout. Do not change directory by guessing a path: use the already-established checkout path from the prior approved local tasks. Do not switch branches, update files, or alter checkout state.

Record the current working directory with:

```bash
pwd
```

Record these versions:

```bash
node --version
npm --version
docker --version
docker compose version
psql --version
uname -a
```

A missing executable is an observation, not permission to install it. Record the command and exit code, then continue only with independent checks that do not require it.

### 3.1 Environment file metadata only

Check whether the local environment file exists and report only its mode, size, and path:

```bash
if test -f infra/local/.env; then
  stat -c '%a %s %n' infra/local/.env
else
  echo 'MISSING: infra/local/.env'
fi
```

Do not use `cat`, `less`, `grep`, `env`, `printenv`, `docker compose config`, or any other command that could display its contents or interpolated secrets.

If it is missing, stop C0 and report BLOCKED. Do not recreate it.

## 4. Configuration file inventory

The expected local files are:

- `infra/local/compose.yaml`
- `infra/local/powersync/powersync.yaml`
- `infra/local/powersync/sync-config.yaml`
- `infra/local/caddy/Caddyfile`
- `infra/local/api/placeholder.mjs`

For each file, report existence, byte size, and SHA-256. Use this exact command:

```bash
for f in \
  infra/local/compose.yaml \
  infra/local/powersync/powersync.yaml \
  infra/local/powersync/sync-config.yaml \
  infra/local/caddy/Caddyfile \
  infra/local/api/placeholder.mjs
do
  if test -f "$f"; then
    wc -c "$f"
    sha256sum "$f"
  else
    printf 'MISSING: %s\n' "$f"
  fi
done
```

Read the five files locally and report only the following non-secret configuration facts:

1. Compose service names and image tags.
2. Whether PostgreSQL is configured for logical replication.
3. Whether PostgreSQL, PowerSync, and API have host-published ports.
4. The proxy's configured loopback host port and upstream route names.
5. Whether the PowerSync configuration still references `http://api:3000/api/auth/jwks`.
6. Whether the Sync Stream remains the synthetic `local_test_records` fixture filtered by `auth.user_id()`.
7. Whether the API source remains a health-only placeholder.

Do not print the contents of `infra/local/.env`, interpolated Compose configuration, credentials, tokens, private keys, or any secret-like values. If a file contains unexpected secret material, do not quote it; report the file and stop.

Do not compare files by running Git. C0 is not authorized to inspect or alter Git state.

## 5. Docker inventory (read-only)

If Docker is available, list containers belonging to the existing Compose project:

```bash
docker ps -a \
  --filter label=com.docker.compose.project=language-learning-platform-local \
  --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
```

Record all returned containers, including stopped containers. Expected service names from the tracked Compose file are:

- `language-learning-platform-local-postgres-1`
- `language-learning-platform-local-api-1`
- `language-learning-platform-local-powersync-1`
- `language-learning-platform-local-proxy-1`

Names may vary with Compose version; use the actual returned IDs/names and do not assume a missing name means a service can be recreated.

For each returned container ID, run this metadata-only inspection, substituting the exact ID:

```bash
docker inspect --format \
'{{.Name}} image={{.Config.Image}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} restarts={{.RestartCount}} mounts={{json .Mounts}} networks={{json .NetworkSettings.Networks}} ports={{json .NetworkSettings.Ports}}' \
<EXACT_CONTAINER_ID>
```

The placeholder must be replaced with the ID returned by `docker ps -a`. Do not execute the literal placeholder.

Do not inspect `.Config.Env`, full container configuration, process command lines, or any field that may expose secrets.

### 5.1 Volumes and networks

List project-labelled volumes and networks:

```bash
docker volume ls --filter label=com.docker.compose.project=language-learning-platform-local
docker network ls --filter label=com.docker.compose.project=language-learning-platform-local
```

For each listed volume, report only name and driver:

```bash
docker volume inspect --format '{{.Name}} driver={{.Driver}}' <EXACT_VOLUME_NAME>
```

For each listed network, report only name, driver, and scope:

```bash
docker network inspect --format '{{.Name}} driver={{.Driver}} scope={{.Scope}}' <EXACT_NETWORK_NAME>
```

Do not inspect volume contents, mount volumes into containers, export volumes, or change any resource.

The tracked Compose file defines three named volumes (`postgres_data`, `caddy_data`, `caddy_config`) and one project network (`backend`). Report actual findings; do not treat this expected inventory as a reason to create missing resources.

### 5.2 Docker resource context

If the Docker daemon is available, record only the following non-secret summary fields from `docker info`: server version, operating system, architecture, total memory, and Docker root directory. Do not dump the full `docker info` output. If obtaining these fields requires a different command or privileged change, omit them and report unavailable.

## 6. PostgreSQL metadata (single read-only query)

Run this only if the PostgreSQL container is already running and its Docker health status is healthy. Use the exact container ID/name obtained in Section 5.

The command opens a read-only transaction, reads server/database/publication metadata, and rolls back:

```bash
docker exec <EXACT_POSTGRES_CONTAINER_ID> sh -lc \
'PGPASSWORD="$POSTGRES_PASSWORD" psql -h 127.0.0.1 -U "$POSTGRES_USER" -d postgres -X -v ON_ERROR_STOP=1 -c "BEGIN READ ONLY; SELECT version(); SHOW wal_level; SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname; SELECT pubname, puballtables FROM pg_publication ORDER BY pubname; SELECT schemaname, tablename FROM pg_publication_tables ORDER BY schemaname, tablename; ROLLBACK;"'
```

The placeholder must be replaced with the exact existing container ID/name. Do not execute it literally.

Report:
- PostgreSQL server version.
- `wal_level`.
- Non-template database names.
- Publication names and whether each publishes all tables.
- Published schema/table names.

Do not select from application tables, inspect learner/evidence rows, alter roles, or run additional queries. Do not retry authentication or change credentials if this command fails. Record the exact exit code and error with secrets redacted.

If PostgreSQL is not running and healthy, skip this section and report NOT RUN with the reason. Do not start it.

## 7. API health and loopback listener

### 7.1 Windows host listener

From PowerShell, inspect the listener on the already-approved local port 8201:

```powershell
Get-NetTCPConnection -State Listen -LocalPort 8201 -ErrorAction SilentlyContinue |
    Select-Object LocalAddress, LocalPort, OwningProcess
```

If the command returns no rows, report no listener observed. Do not kill or identify/modify the owning process beyond reporting its PID.

### 7.2 API health request

Only if the existing API and proxy containers are both already running and healthy, issue this single GET request from the existing WSL environment:

```bash
curl -i --max-time 5 http://api.localhost:8201/health
```

Expected behavior from the tracked placeholder implementation is HTTP 200 with a JSON response identifying `role: local-placeholder` and `productApiImplemented: false`.

Record status code, response body (only if it contains no secret or personal data), and exit code. This is the only HTTP request authorized by C0.

Do not request any other API path. In particular, do not request `sync.localhost:8201`, PowerSync health/probe endpoints, JWKS, or any endpoint that might initialize authentication or synchronization.

If either container is not already healthy, skip the request and report NOT RUN. Do not start services or retry through another route.

## 8. Logs (optional, bounded, redacted)

Logs are optional. They may be inspected only for containers already running. If inspected:

- Use at most the most recent 50 lines per relevant container.
- Do not enable debug logging or change log levels.
- Do not inspect stopped-container logs.
- Redact tokens, credentials, connection strings, private keys, and any personal data before including excerpts.
- If logs contain suspected secrets or personal data, stop reading that log and report the concern without reproducing the content.

No log-following, polling, or waiting for new activity.

## 9. Stop conditions

Stop the affected section immediately and report the condition if:

- `infra/local/.env` is missing.
- Any expected configuration file is missing or contains unexpected secret material.
- A container, volume, network, image, or route is unexpected or unfamiliar.
- A required dependency is stopped, unhealthy, or absent.
- A read-only command fails or requires a different method.
- PostgreSQL authentication fails.
- The API health request does not return the expected result.
- A service appears to contact a non-local endpoint.
- Any check would require installation, elevated permissions not already available, a configuration change, a service action, a database mutation, or a port/routing change.

A stop condition does not necessarily mean Phase C fails. Report PASS/PARTIAL/BLOCKED for C0 based on what was safely observed. Do not troubleshoot or retry.

## 10. Required runner report

Return facts only, using this structure:

```text
LLP-PHASEC-C0-READONLY-001-RESULT

Status: PASS / PARTIAL / BLOCKED
Execution mode: READ-ONLY
Files changed: NONE
Services changed: NONE
Database mutations: NONE
Installations: NONE
Git operations: NONE
PowerSync API/SDK connection: NONE
PowerSync connect() calls: NONE
Browser interaction/data changes: NONE

1. Working directory and runtime versions
2. infra/local/.env presence, mode and size (never contents)
3. Configuration file existence, byte sizes and SHA-256 hashes
4. Non-secret configuration observations
5. Docker containers, image tags, state, health and restart counts
6. Docker volumes (names and drivers only)
7. Docker networks (names, drivers and scope only)
8. PostgreSQL metadata query and exact exit code, or reason skipped
9. Windows port 8201 listener observation
10. API health GET result and exact exit code, or reason skipped
11. Optional bounded log observations
12. Stop conditions, errors, skipped checks and deviations
13. Exact commands executed and exit codes

Do not make a Phase C architecture recommendation or claim that synchronization works.
```

For every command, distinguish:
- PASS: executed and observed expected result.
- FAIL: executed and returned an unexpected result.
- NOT RUN: intentionally skipped because its preconditions were not met.
- BLOCKED: could not safely continue.

Do not omit failed/skipped commands from the report.

## 11. Completion and handoff

After reporting, Claude remains idle. No follow-up task is implied.

GPT will review the factual inventory and determine whether C0 is sufficient, whether the Phase C plan needs revision, and whether a separate C1 design/execution specification can be prepared.

**This task does not authorize C1, any PowerSync connection, any API implementation, any installation, any Git operation, any service change, or any Phase C test.**

---

## Approval

**Await Lucas's explicit approval of this exact file before running anything.**
