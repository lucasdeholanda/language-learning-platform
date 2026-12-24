# LLP-PHASEC-C1-A-READONLY-001 — Live C1 Preflight Inventory

**Status:** Executable read-only task; no mutation authority.  
**Repository:** lucasdeholanda/language-learning-platform  
**Branch:** design/v0-plan-revision-2  
**Related approval:** Lucas approved all six C1 design decisions. This task covers C1-A only.

## Summary for Lucas

Establish the live state of the existing local PowerSync stack before any C1 implementation.
Inspect container versions, mounted API/PowerSync/Caddy configuration, PostgreSQL publication/table/role metadata, and current routing boundaries.
Use only existing Docker/WSL tools and read-only SQL; do not install software, restart services, access record contents, or expose secrets.
Issuer-validation support for the exact PowerSync build must be demonstrated or reported unresolved; C1-B must not start while that decision remains unresolved.

## 1. Objective

Capture the minimum live evidence needed to write safe, exact C1-B (disposable API and key material) and C1-C (PostgreSQL publication) execution tasks.

This task is inventory only. It must not create or modify API files, keys, database objects, grants, publications, containers, images, volumes, networks, routes, ports, or repository state.

The task may report that a prerequisite is absent or cannot be established. It must not repair it.

## 2. Authority and boundaries

**Execution class:** read-only inspection. No approval to mutate anything is included or implied.

### Allowed

- Read Docker, Compose, container, image, mount, and network metadata.
- Read the currently mounted PowerSync YAML, Sync Stream YAML, API placeholder source, and Caddyfile from their running containers.
- Read PowerSync/PostgreSQL configuration metadata without displaying secret values.
- Run read-only PostgreSQL catalog queries inside the existing PostgreSQL container, wrapped in a read-only transaction.
- Record versions, image IDs/digests, container state, health, restart counts, mount destinations, and the current loopback port binding.
- Report exact observations and stop conditions.

### Prohibited

- No docker compose up/down/restart/stop/start/pull/build, no docker run, no image downloads, and no container recreation.
- No docker exec command other than the explicitly listed read-only cat, environment-name inspection, and psql catalog queries below.
- No service logs. Do not risk printing credentials or connection strings from logs.
- No reading, printing, copying, hashing, or editing infra/local/.env or any secret file.
- No reading database rows or record payloads. Catalog metadata only.
- No SQL writes, DDL, role changes, grants, publication changes, migrations, or transactions other than BEGIN READ ONLY followed by COMMIT.
- No key generation, JWT generation, token requests, JWKS requests, API requests, browser use, PowerSync SDK use, or connect().
- No package installs, downloads, version changes, or external network requests.
- No Caddy, DNS, hosts-file, firewall, proxy, port, or network changes.
- No Git commands, branch changes, staging, commits, pushes, CI, or PR.
- No cleanup, backup/restore, volume reset, retry, or repair.

If a command would need to exceed these boundaries, stop and report rather than improvising.

## 3. Execution environment

Run in the existing WSL Ubuntu environment used for the completed C0 inventory. Use the existing repository checkout only as a location from which to enter infra/local; do not change its branch, HEAD, files, or working-tree state.

Start from the repository root:

~~~bash
cd infra/local
~~~

Confirm the ignored environment file exists without reading it:

~~~bash
if [ -f .env ]; then
  printf 'LOCAL_ENV_FILE_PRESENT\\n'
else
  printf 'LOCAL_ENV_FILE_MISSING — STOP\\n'
fi
~~~

If it is missing, stop. Do not recreate it or inspect backups.

Record the installed tool versions:

~~~bash
docker --version
docker compose version
~~~

If either command is unavailable, stop. Do not install or repair Docker.

## 4. Container inventory

List only containers belonging to the existing Compose project:

~~~bash
docker ps -a \\
  --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
  --format 'table {{.ID}}\\t{{.Names}}\\t{{.Image}}\\t{{.Status}}\\t{{.Ports}}'
~~~

Expected services and image tags from the tracked Compose file:

| Service | Expected image |
|---|---|
| postgres | postgres:18.7-bookworm |
| api | node:26.15.1-bookworm-slim |
| powersync | journeyapps/powersync-service:1.32.2-next |
| proxy | caddy:2.11.9-alpine |

Do not assume container IDs or image digests. Identify each service from the Compose service label and inspect only the selected non-secret metadata.

~~~bash
for service in postgres api powersync proxy; do
  ids="$(docker ps -aq \\
    --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
    --filter "label=com.docker.compose.service=$service")"
  count="$(printf '%s\\n' "$ids" | sed '/^$/d' | wc -l | tr -d ' ')"
  printf '\\nSERVICE=%s CONTAINER_COUNT=%s\\n' "$service" "$count"
  if [ "$count" = '1' ]; then
    docker inspect --format \\
      'name={{.Name}} image={{.Config.Image}} image_id={{.Image}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} restart_count={{.RestartCount}}' \\
      "$ids"
    docker inspect --format \\
      '{{range .NetworkSettings.Networks}}{{printf "network=%s ip=%s\\n" .NetworkID .IPAddress}}{{end}}' \\
      "$ids"
    docker inspect --format \\
      '{{range .NetworkSettings.Ports}}{{printf "container_port=%s bindings=%v\\n" . $}}{{end}}' \\
      "$ids"
  else
    printf 'SERVICE_IDENTITY_NOT_UNIQUE — do not exec into this service\\n'
  fi
done
~~~

If the installed Docker template engine rejects the port-format command, report that command and its error. Do not replace it with a broader docker inspect that prints the full configuration or environment.

For the PowerSync image, record the local repository digest if present:

~~~bash
docker image inspect \\
  --format 'image_id={{.Id}} repo_digests={{json .RepoDigests}}' \\
  journeyapps/powersync-service:1.32.2-next
~~~

If the image reference is absent or the command fails, report it. Do not pull the image.

### Container stop conditions

- Missing or duplicate service container: report and do not exec into that service.
- Unexpected image tag: report and stop the inventory before proceeding to config/DB inspection.
- Any service stopped, restarting, or unhealthy: record it; do not start/restart it. You may continue only with read-only inspection of other currently running services.
- Any unexpected host-published port or non-loopback binding: report and stop.
- Do not infer service health from container state alone.

## 5. Mount and effective configuration inspection

First record only the mount source/destination and read/write mode for the API, PowerSync, and proxy containers. Use the exact container IDs found in Section 4:

~~~bash
for service in api powersync proxy; do
  ids="$(docker ps -aq \\
    --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
    --filter "label=com.docker.compose.service=$service")"
  count="$(printf '%s\\n' "$ids" | sed '/^$/d' | wc -l | tr -d ' ')"
  if [ "$count" = '1' ]; then
    printf '\\nMOUNTS_FOR=%s\\n' "$service"
    docker inspect --format \\
      '{{range .Mounts}}{{printf "source=%s destination=%s writable=%t\\n" .Source .Destination .RW}}{{end}}' \\
      "$ids"
  fi
done
~~~

Proceed only for containers that are currently running and uniquely identified.

Read the effective mounted PowerSync configuration and Sync Stream configuration:

~~~bash
powersync_id="$(docker ps -q \\
  --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
  --filter 'label=com.docker.compose.service=powersync')"

docker exec "$powersync_id" sh -lc '
  printf "%s\\n" "--- /config/powersync.yaml ---"
  cat /config/powersync.yaml
  printf "%s\\n" "--- /config/sync-config.yaml ---"
  cat /config/sync-config.yaml
'
~~~

Read the currently mounted placeholder API source:

~~~bash
api_id="$(docker ps -q \\
  --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
  --filter 'label=com.docker.compose.service=api')"

docker exec "$api_id" sh -lc '
  printf "%s\\n" "--- /app/placeholder.mjs ---"
  cat /app/placeholder.mjs
'
~~~

Read the currently mounted Caddy routing configuration:

~~~bash
proxy_id="$(docker ps -q \\
  --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
  --filter 'label=com.docker.compose.service=proxy')"

docker exec "$proxy_id" sh -lc '
  printf "%s\\n" "--- /etc/caddy/Caddyfile ---"
  cat /etc/caddy/Caddyfile
'
~~~

If any container is not running, is not uniquely identified, or lacks the expected shell/path, stop that inspection and report it. Do not use an alternative container, copy files out, or inspect the host .env.

The expected current configuration is:
- PowerSync source and storage connection values are injected through environment references; never print their resolved values.
- client_auth.jwks_uri points to http://api:3000/api/auth/jwks.
- client_auth.audience contains powersync.
- Sync Stream local_test_records filters on owner_id = auth.user_id().
- The API source is still the health-only placeholder.
- Caddy routes api.localhost to api:3000 and sync.localhost to powersync:8080.

If actual content differs, report the difference exactly, excluding secrets, and stop. Do not edit configuration.

## 6. PostgreSQL catalog inventory

Only continue if the PostgreSQL container is running and uniquely identified.

Read the two non-secret database/role selector names from the container environment. These are identifiers, not passwords:

~~~bash
postgres_id="$(docker ps -q \\
  --filter 'label=com.docker.compose.project=language-learning-platform-local' \\
  --filter 'label=com.docker.compose.service=postgres')"

docker exec "$postgres_id" sh -lc '
  printf "APP_DB_NAME=%s\\n" "$APP_DB_NAME"
  printf "PS_SOURCE_USER=%s\\n" "$PS_SOURCE_USER"
'
~~~

Expected values are APP_DB_NAME=llp_app and PS_SOURCE_USER=powersync_source. If either differs or is empty, stop and report the values. Do not print any other environment variable.

Run the following catalog-only SQL against the existing application database. It is enclosed in an explicit read-only transaction and does not read application rows:

~~~bash
docker exec "$postgres_id" sh -lc '
  psql -X -U "$POSTGRES_USER" -d "$APP_DB_NAME" \\
    -v ON_ERROR_STOP=1 -P pager=off <<'"'"'SQL'"'"'
BEGIN READ ONLY;

SELECT current_database() AS database_name,
       current_setting('"'wal_level'"') AS wal_level;

SELECT pubname, puballtables
FROM pg_publication
ORDER BY pubname;

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
ORDER BY pubname, schemaname, tablename;

SELECT to_regclass('"'public.llp_test_records'"') IS NOT NULL
       AS source_table_exists;

SELECT c.relname AS table_name,
       pg_get_userbyid(c.relowner) AS table_owner,
       c.relreplident AS replica_identity_code,
       CASE c.relreplident
         WHEN '"'d'"' THEN '"'default'"'
         WHEN '"'n'"' THEN '"'nothing'"'
         WHEN '"'f'"' THEN '"'full'"'
         WHEN '"'i'"' THEN '"'index'"'
       END AS replica_identity
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = '"'public'"'
  AND c.relname = '"'llp_test_records'"';

SELECT grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = '"'public'"'
  AND table_name = '"'llp_test_records'"'
ORDER BY grantee, privilege_type;

SELECT has_database_privilege('"'powersync_source'"', current_database(), '"'CONNECT'"')
       AS source_role_can_connect,
       has_schema_privilege('"'powersync_source'"', '"'public'"', '"'USAGE'"')
       AS source_role_has_schema_usage,
       CASE WHEN to_regclass('"'public.llp_test_records'"') IS NOT NULL
         THEN has_table_privilege('"'powersync_source'"', '"'public.llp_test_records'"', '"'SELECT'"')
         ELSE false
       END AS source_role_can_select_fixture;

COMMIT;
SQL
'
~~~

Then inspect the source role attributes in the existing postgres database:

~~~bash
docker exec "$postgres_id" sh -lc '
  psql -X -U "$POSTGRES_USER" -d postgres \\
    -v ON_ERROR_STOP=1 -P pager=off \\
    -c "BEGIN READ ONLY; SELECT rolname, rolreplication, rolbypassrls FROM pg_roles WHERE rolname = '''powersync_source'''; COMMIT;"
'
~~~

If psql is unavailable inside the existing PostgreSQL container, the query fails, or any command reports an error, stop and report it. Do not install a client, retry with a different user, or use a write-capable workaround.

### Database interpretation

Expected design baseline:
- wal_level=logical.
- public.llp_test_records exists.
- Its replica identity is FULL.
- No powersync publication exists yet, consistent with the completed C0 inventory.
- If a publication named powersync exists, its membership must be inspected and reported; do not alter it.
- The source role is powersync_source, has REPLICATION and BYPASSRLS, and can connect/use the schema/read the fixture table.

Any unexpected publication, broad membership, missing table, different replica identity, role mismatch, or unexpected grants is a stop-and-report condition for C1-C. Do not infer that the initialization script has run merely because it exists in the repository.

## 7. Issuer-validation decision gate

This is a mandatory C1-A finding. Do not change the PowerSync config or attempt a token connection to test it.

The currently published official self-hosted configuration reference documents client_auth.jwks_uri, client_auth.jwks, and client_auth.audience, but does not document an issuer setting in that section:

- https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- https://docs.powersync.com/configuration/auth/overview

That absence is a warning, not by itself conclusive proof about the exact 1.32.2-next binary.

Report all of the following:
1. Exact running PowerSync image tag, image ID, and local repo digest (if available).
2. Effective mounted client_auth configuration, with no resolved secrets.
3. Whether the running configuration or its locally available schema explicitly exposes an issuer validation setting.
4. Whether the exact image's bundled metadata/schema can establish issuer validation behavior without installing, downloading, or changing anything.
5. The evidence source and confidence level.

Do not inspect arbitrary filesystem locations, dump the container filesystem, read logs, download source, or make external requests as part of this task.

**Decision rule:** unless the exact 1.32.2-next build provides clear, version-specific evidence that PowerSync validates the exact iss claim as required, classify issuer enforcement as UNRESOLVED or NOT DOCUMENTED. In either case, C1-B must not proceed. Return the finding to GPT/Lucas for the configuration/version decision already required by the approved design.

Do not weaken the requirement to signature + audience only. Do not assume that API-side issuer validation substitutes for PowerSync-side issuer validation.

## 8. Required result report

Return facts only using this structure:

~~~text
LLP-PHASEC-C1-A-READONLY-001-RESULT

Status: PASS / PARTIAL / FAIL / BLOCKED
Execution mode: READ-ONLY
Repository files changed: NONE
Git operations: NONE
Containers/images/networks/volumes changed: NONE
Database rows/schema/roles/grants/publications changed: NONE
Environment/secrets read or displayed: NONE
Installs/downloads/external requests: NONE
API/JWKS/token requests: NONE
PowerSync SDK/connect() calls: NONE

1. WSL, Docker and Compose versions (exact output and exit codes)
2. Presence-only result for infra/local/.env
3. Container inventory: service, ID, image tag, image ID, state, health, restart count
4. Published port bindings and network metadata
5. PowerSync image repo digest, if locally available
6. Mount source/destination/read-write metadata
7. Effective mounted PowerSync config and Sync Stream config (secret-free)
8. API placeholder source behavior
9. Caddy route configuration
10. APP_DB_NAME and PS_SOURCE_USER only
11. PostgreSQL catalog query output and exit codes
12. Issuer-validation finding, evidence and confidence
13. Stop conditions, skipped checks, errors and deviations
14. Confirmation that no state changed
~~~

Do not include .env contents, passwords, tokens, private keys, connection strings, record contents, or unrelated environment variables in the report.

## 9. Completion and next gates

C1-A completion is an inventory result, not C1 PASS and not authorization to implement.

After reporting:
- GPT reconciles the findings with the approved C1 design.
- If issuer validation is unresolved or unsupported, stop and return to Lucas before C1-B.
- If the API routing, Node runtime, image, or local secret-handling assumptions differ, GPT drafts a revised proposal; Claude must not redesign them.
- C1-B (API and key material) and C1-C (PostgreSQL publication/grant) remain separate task files and separate approval gates.
- C1-C must not be executed before its own exact task is approved, even if C1-A confirms the database is ready.

**This file authorizes only the read-only inspection explicitly listed above.**
