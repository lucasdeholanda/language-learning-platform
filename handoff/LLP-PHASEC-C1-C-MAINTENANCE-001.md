# LLP-PHASEC-C1-C-MAINTENANCE-001 — Quiesce PowerSync and Narrow the Existing Publication

**Status:** PROPOSED EXECUTION TASK — NOT APPROVED  
**Repository:** \`lucasdeholanda/language-learning-platform\`  
**Target branch:** \`design/v0-plan-revision-2\`  
**Scope:** Briefly stop and restart the existing PowerSync service, preserving its existing PostgreSQL logical replication slot, and narrow the existing publication in \`llp_app\`. No execution is authorized by publication of this document.

## Summary for Lucas

The original C1-C task correctly stopped because PowerSync was actively streaming through logical slot \`powersync_1_5321\`.  
This revised maintenance task proposes a short, controlled PowerSync outage, verifies that the existing slot becomes inactive but remains valid, and preserves it throughout the publication correction.  
It then narrows \`powersync\` to \`public.llp_test_records\`, restarts PowerSync without recreating containers, and verifies that the same slot resumes streaming.  
This task includes a service stop/start and database publication mutation; Claude must run nothing until Lucas explicitly approves this exact task.

## 1. Evidence and current state

C1-C preflight result reported:

- PostgreSQL container full ID: \`65b19fed98abb72f14813ffeea928d34fc3149fff9a93c1249d216c0f9a6813d\`
- PostgreSQL image: \`postgres:18.7-bookworm\`
- Database: \`llp_app\`
- Publication: \`powersync\`, owner \`llp_bootstrap\`
- Publication currently has \`puballtables=true\`, all four DML operation flags true, \`pubviaroot=false\`.
- Current publication membership: exactly \`public.llp_test_records\`.
- Table owner: \`llp_app\`; ordinary table; not a partition; replica identity FULL.
- \`powersync_source\` has SELECT only on the fixture table.
- Logical replication slot: \`powersync_1_5321\`, plugin \`pgoutput\`, database \`llp_app\`, active.
- Active sender: user \`powersync_source\`, application \`powersync/1.32.2\`, client address \`172.18.0.4\`, state \`streaming\`.

The C1-C attempt performed no mutation. The live publication remains broad.

## 2. Rationale and safety model

PostgreSQL logical replication slots preserve the consumer's replication position and required WAL. Stopping the consumer disconnects the active streaming session but does not, by itself, require dropping the persistent slot. The slot must be verified after stopping; do not assume it survived or is valid.

PostgreSQL documents that logical replication slots reserve WAL and that an abandoned slot can eventually cause disk exhaustion. Keep the maintenance interval short and do not drop/recreate the slot:
- https://www.postgresql.org/docs/18/logical-replication-subscription.html
- https://www.postgresql.org/docs/18/view-pg-replication-slots.html

PowerSync's self-hosted service consumes the source database's logical replication stream:
- https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- https://docs.powersync.com/configuration/source-db/setup

The intended sequence is:

1. Read-only preflight and exact runtime identity checks.
2. Stop only the existing Compose \`powersync\` service using \`docker compose stop powersync\`.
3. Verify its container is stopped and the existing PostgreSQL slot is inactive, still present, and not invalidated.
4. While the slot is inactive, replace the publication in one PostgreSQL transaction.
5. Verify the exact publication metadata and membership.
6. Start only the existing Compose \`powersync\` service using \`docker compose start powersync\`.
7. Verify the same slot becomes active again, with the expected PowerSync application and streaming connection, and verify the publication remains restricted.

Do not run \`docker compose down\`, \`up\`, \`restart\`, \`rm\`, \`create\`, or \`up --force-recreate\`. Do not remove or recreate the PostgreSQL slot.

## 3. Approval boundary and impact

This is a proposed execution handoff. Claude must not run it unless Lucas explicitly approves this exact document/task.

If approved, Lucas is authorizing only:
- read-only Docker metadata inspection and catalog queries listed here;
- stopping and starting the existing PowerSync Compose service, without recreating it;
- dropping and recreating the \`powersync\` publication in \`llp_app\`, exactly as specified;
- read-only verification afterward.

The planned user-visible impact is temporary PowerSync unavailability while the service is stopped. Existing clients may temporarily be unable to sync. The API and proxy remain running; PostgreSQL remains running. Do not stop any other service.

This task does not authorize:
- PostgreSQL container stop/start/restart/recreate;
- API or proxy lifecycle actions;
- Docker image pulls/builds, installs, downloads, or tool installation;
- any local repository edit, Git mutation, commit, push, PR, CI, merge, or deployment;
- API, JWKS, token, or SDK requests, including \`connect()\`;
- reading application rows, payloads, secrets, passwords, connection strings, or \`.env\` contents;
- dropping, invalidating, advancing, recreating, or otherwise manipulating any replication slot;
- changing roles, grants, tables, schemas, databases, WAL settings, Compose files, or PowerSync config;
- automatic retries, fallback commands, or any unlisted mutation.

If Claude cannot read any command/SQL exactly from this file, stop. Do not copy or rewrite blocked code in chat to bypass the reader.

## 4. Exact preflight — no changes

Run from the existing repository root in WSL Ubuntu. Do not change branches or modify files.

### 4.1 Confirm PostgreSQL and PowerSync container identities

~~~bash
postgres_id="$(docker compose -f infra/local/compose.yaml ps -q postgres)"
powersync_id="$(docker compose -f infra/local/compose.yaml ps -q powersync)"
if [ -z "$postgres_id" ] || [ -z "$powersync_id" ]; then
  echo "BLOCKED: expected PostgreSQL and PowerSync Compose containers not found"
  exit 20
fi
docker inspect --format '{{.Id}} {{.Config.Image}} {{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} {{.RestartCount}}' "$postgres_id"
docker inspect --format '{{.Id}} {{.Config.Image}} {{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} {{.RestartCount}}' "$powersync_id"
~~~

PostgreSQL full container ID must equal the C1-A2/C1-C ID above. If not, stop. PowerSync must be the existing Compose service container, running before maintenance. Record its full ID and image. Do not assume its ID from an earlier result.

### 4.2 Read-only database preflight

~~~bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;

SELECT current_database() AS connected_database,
       current_user AS connected_role,
       current_setting('server_version') AS server_version,
       current_setting('wal_level') AS wal_level,
       current_setting('max_slot_wal_keep_size') AS max_slot_wal_keep_size;

SELECT pubname, pubowner::regrole::text AS owner,
       puballtables, pubinsert, pubupdate, pubdelete, pubtruncate,
       pubviaroot
FROM pg_publication
ORDER BY pubname;

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
ORDER BY pubname, schemaname, tablename;

SELECT slot_name, plugin, slot_type, database, active, active_pid,
       restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size,
       invalidation_reason
FROM pg_replication_slots
WHERE database = current_database()
ORDER BY slot_name;

SELECT pid, usename, application_name, client_addr, state
FROM pg_stat_replication
ORDER BY pid;

COMMIT;
SQL
~~~

Required preflight state:

1. Database is \`llp_app\`; role is \`llp_bootstrap\`; PostgreSQL is 18.7; \`wal_level=logical\`.
2. Exactly one publication exists: \`powersync\`, owner \`llp_bootstrap\`, \`puballtables=true\`, INSERT/UPDATE/DELETE/TRUNCATE true, \`pubviaroot=false\`.
3. Membership is exactly \`public.llp_test_records\`.
4. Exactly one logical slot exists for \`llp_app\`: \`powersync_1_5321\`, plugin \`pgoutput\`, database \`llp_app\`, active true, not invalidated.
5. Exactly one sender exists and matches user \`powersync_source\`, application \`powersync/1.32.2\`, client \`172.18.0.4\`, state \`streaming\`.
6. \`max_slot_wal_keep_size\` and slot WAL status are recorded. If \`wal_status\` is not \`reserved\`, \`safe_wal_size\` is zero/negative/NULL while the limit is finite, or \`invalidation_reason\` is non-NULL, stop and report. If \`max_slot_wal_keep_size=-1\` (unbounded), stop and request a separate Lucas decision on WAL-retention risk; do not proceed under this task.
7. No unexpected slot, sender, publication, or membership exists.

If any preflight condition fails, stop before stopping PowerSync.

## 5. Quiesce PowerSync

Only after the preflight passes:

~~~bash
docker compose -f infra/local/compose.yaml stop powersync
~~~

This is the only permitted container lifecycle command in the task. Do not use \`docker stop\` with a different container, and do not stop the API, proxy, or PostgreSQL.

Then verify Docker metadata:

~~~bash
docker inspect --format '{{.Id}} {{.State.Status}} {{.State.ExitCode}} {{.State.FinishedAt}}' "$powersync_id"
~~~

The container must be the same full ID recorded in Section 4.1 and must be stopped. If the stop command fails, the container is still running, or the ID changed, stop and report. Do not force-kill it.

### 5.1 Verify the slot is retained and inactive

Run:

~~~bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;

SELECT slot_name, plugin, slot_type, database, active, active_pid,
       restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size,
       invalidation_reason
FROM pg_replication_slots
WHERE slot_name = 'powersync_1_5321'
  AND database = 'llp_app';

SELECT pid, usename, application_name, client_addr, state
FROM pg_stat_replication
WHERE usename = 'powersync_source'
   OR application_name = 'powersync/1.32.2';

COMMIT;
SQL
~~~

Proceed only if:
- exactly one row exists for slot \`powersync_1_5321\`;
- it is still a logical \`pgoutput\` slot in \`llp_app\`;
- \`active=false\`, \`active_pid IS NULL\`;
- \`invalidation_reason IS NULL\`;
- \`wal_status='reserved'\`;
- the query returns zero PowerSync replication sender rows.

If the slot is absent, active, invalidated, or has a different state, do not attempt to repair or recreate it. Leave PowerSync stopped and report. If any PowerSync sender remains, do not mutate the publication.

## 6. Publication replacement transaction

Run only after Sections 4 and 5 pass and the slot is confirmed retained/inactive.

~~~bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN;

DROP PUBLICATION powersync;

CREATE PUBLICATION powersync
FOR TABLE public.llp_test_records;

DO $verify$
DECLARE
  publication_count integer;
  membership_count integer;
BEGIN
  SELECT count(*)
  INTO publication_count
  FROM pg_publication
  WHERE pubname = 'powersync'
    AND pubowner::regrole::text = current_user
    AND puballtables = false
    AND pubinsert = true
    AND pubupdate = true
    AND pubdelete = true
    AND pubtruncate = true
    AND pubviaroot = false;

  IF publication_count <> 1 THEN
    RAISE EXCEPTION 'Publication metadata verification failed';
  END IF;

  SELECT count(*)
  INTO membership_count
  FROM pg_publication_tables
  WHERE pubname = 'powersync';

  IF membership_count <> 1
     OR NOT EXISTS (
       SELECT 1
       FROM pg_publication_tables
       WHERE pubname = 'powersync'
         AND schemaname = 'public'
         AND tablename = 'llp_test_records'
     ) THEN
    RAISE EXCEPTION 'Publication membership verification failed';
  END IF;
END
$verify$;

SELECT pubname, pubowner::regrole::text AS owner,
       puballtables, pubinsert, pubupdate, pubdelete, pubtruncate,
       pubviaroot
FROM pg_publication
WHERE pubname = 'powersync';

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
WHERE pubname = 'powersync'
ORDER BY schemaname, tablename;

COMMIT;
SQL
~~~

Do not add \`IF EXISTS\`, retries, alternate SQL, grants, or any other mutation. If the transaction fails, report exact output and exit code. Do not attempt a second correction. The publication may be absent or partially changed only if PostgreSQL reports an unexpected transaction outcome; do not guess. Keep PowerSync stopped and request a new plan.

## 7. Verify publication and retained slot before restart

Run read-only catalog checks in a fresh transaction. Confirm:
- publication \`powersync\` exists exactly once;
- owner is \`llp_bootstrap\`;
- \`puballtables=false\`;
- INSERT, UPDATE, DELETE, TRUNCATE true;
- \`pubviaroot=false\`;
- membership is exactly \`public.llp_test_records\`;
- slot \`powersync_1_5321\` still exists, remains valid, and is inactive;
- no PowerSync replication sender exists while the service is stopped.

If any check fails, do not start PowerSync automatically and do not make further database changes. Report and wait for Lucas/GPT direction.

## 8. Restart the existing PowerSync service

Only after Section 7 passes:

~~~bash
docker compose -f infra/local/compose.yaml start powersync
~~~

This must start the same existing container ID recorded in Section 4.1. It must not create or recreate a container. If Compose reports that it would create/recreate the service, stop and report without proceeding.

Verify Docker metadata and PostgreSQL state. Poll read-only catalog state at most 12 times, 5 seconds apart (maximum 60 seconds), using only the query below. Do not use a shell loop that hides individual failures; report each attempt and exit code. If the slot has not resumed after 60 seconds, stop polling and report; do not restart again.

~~~bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;

SELECT slot_name, plugin, slot_type, database, active, active_pid,
       wal_status, safe_wal_size, invalidation_reason
FROM pg_replication_slots
WHERE slot_name = 'powersync_1_5321'
  AND database = 'llp_app';

SELECT pid, usename, application_name, client_addr, state
FROM pg_stat_replication
ORDER BY pid;

SELECT pubname, pubowner::regrole::text AS owner,
       puballtables, pubinsert, pubupdate, pubdelete, pubtruncate,
       pubviaroot
FROM pg_publication
WHERE pubname = 'powersync';

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
WHERE pubname = 'powersync'
ORDER BY schemaname, tablename;

COMMIT;
SQL
~~~

Success requires:
- same PowerSync container ID is running and healthy;
- same slot \`powersync_1_5321\` exists, is active, and is not invalidated;
- exactly one streaming sender matches \`powersync_source\`, \`powersync/1.32.2\`, and expected source address \`172.18.0.4\`;
- publication remains \`puballtables=false\` with exactly \`public.llp_test_records\`;
- no unexpected publication or slot appeared.

If restart or verification fails, do not restart a second time, drop/recreate the slot, alter config, or change the publication. Report the exact state and wait for a new plan.

## 9. Tracked bootstrap-script follow-up

The tracked file \`infra/local/postgres/init/10-local-init.sh\` still declares \`CREATE PUBLICATION powersync FOR ALL TABLES;\`. This maintenance task does not modify it. A separate remote-only repository correction must be proposed and approved so fresh database initialization does not recreate the broad publication.

## 10. Required result format

Return:

~~~text
LLP-PHASEC-C1-C-MAINTENANCE-001-RESULT

Status: PASS / PARTIAL / BLOCKED

1. Lucas approval reference for this exact task.
2. PostgreSQL full container ID/image/state/health/restart count and comparison with C1-A2.
3. PowerSync full container ID/image/state/health/restart count before maintenance.
4. Exact preflight database identity, role, wal_level, and slot WAL-retention settings.
5. Exact publication metadata and membership before maintenance.
6. Exact slot metadata and replication sender before maintenance.
7. PowerSync stop command/result and container identity/state after stop.
8. Slot retained/inactive verification and sender count after stop.
9. Publication transaction output and exit code, or explicit NOT RUN.
10. Publication/slot post-mutation verification before restart.
11. PowerSync start command/result and whether the same container ID was retained.
12. Slot reactivation and streaming sender verification, including attempts and elapsed time.
13. Final publication metadata and exact membership.
14. Errors, skipped steps, and deviations.
15. Confirmation no application rows, payloads, secrets, passwords, tokens, or .env contents were read or printed.
16. Confirmation the slot was never dropped/recreated/altered; no other container was stopped; no image pulls, installs, API/JWKS/token requests, SDK connections, Git mutations, or bootstrap-script edits occurred.
~~~

## 11. Stop conditions

Stop immediately if:
- Lucas has not explicitly approved this exact task;
- PostgreSQL full container ID differs from C1-A2;
- either Compose service/container cannot be identified unambiguously;
- PowerSync is not running before maintenance;
- any database, publication, membership, slot, sender, role, or WAL-retention preflight differs from the expected state;
- \`max_slot_wal_keep_size=-1\`, slot WAL status is not \`reserved\`, slot is invalidated, or safe WAL headroom is insufficient;
- stopping PowerSync does not produce a clean stopped state and an inactive, retained, valid slot;
- any replication sender remains after stopping PowerSync;
- the publication transaction or any verification query fails;
- PowerSync cannot be started as the same existing container;
- the existing slot does not resume within the bounded verification window;
- any action would require an unlisted operation, secret access, install, image pull, or additional mutation.

A PASS means only that the publication was narrowed and the existing PowerSync replication slot resumed. It does not authorize C1-B, C1-D, C2, issuer-policy changes, or the separate bootstrap-script correction.

**Claude runs nothing until Lucas explicitly approves this exact task.**
