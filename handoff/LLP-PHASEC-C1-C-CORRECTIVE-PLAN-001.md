# LLP-PHASEC-C1-C-CORRECTIVE-PLAN-001 — Narrow the Existing PostgreSQL Publication

**Status:** PROPOSED EXECUTION TASK — NOT APPROVED  
**Repository:** \`lucasdeholanda/language-learning-platform\`  
**Target branch:** \`design/v0-plan-revision-2\`  
**Scope:** Correct the existing publication in \`llp_app\` only. No implementation or execution is authorized by publication of this document.

## Summary for Lucas

Replace the existing \`powersync\` publication, currently marked \`FOR ALL TABLES\`, with a publication containing only \`public.llp_test_records\`.  
Use a read-only preflight, require the exact expected runtime and database state, and stop if any logical replication slot or active replication connection exists.  
Perform the replacement transactionally, preserve the existing publication name, owner, operation flags, table data, and grants, then verify the exact catalog state.  
This is a proposed task for Lucas's explicit approval; Claude must run nothing until Lucas approves this exact task.

## 1. Evidence and problem statement

C1-A2 established the following in the same PostgreSQL container reported by C1-A:

- Container ID: \`65b19fed98abb72f14813ffeea928d34fc3149fff9a93c1249d216c0f9a6813d\`
- PostgreSQL image: \`postgres:18.7-bookworm\`
- Database: \`llp_app\`
- Publication: \`powersync\`
- Owner: \`llp_bootstrap\`
- \`puballtables = true\`
- Operation flags: INSERT, UPDATE, DELETE, TRUNCATE all enabled
- \`pubviaroot = false\`
- Current catalog membership: \`public.llp_test_records\`
- Fixture table owner: \`llp_app\`
- Fixture replica identity: FULL
- \`powersync_source\` had SELECT on the fixture table.

The current membership view lists only the fixture table, but \`puballtables = true\` means the publication includes eligible tables created in \`llp_app\` in the future. This exceeds the approved single-table scope.

C1-A2 did not establish who or what created the publication. Do not attribute its creation to a script, person, or process.

The tracked bootstrap script \`infra/local/postgres/init/10-local-init.sh\` currently contains \`CREATE PUBLICATION powersync FOR ALL TABLES;\`. This is a separate recurrence risk for a newly initialized database. This task does not modify that file; a separate remote-only repository correction must be proposed and approved before relying on fresh-volume initialization.

## 2. PostgreSQL behavior and selected correction

PostgreSQL does not allow \`ALTER PUBLICATION ... SET TABLE ...\` to convert a publication already defined as \`FOR ALL TABLES\`. PostgreSQL's own publication regression test expects that command to fail with the error that tables cannot be added to or dropped from a FOR ALL TABLES publication:
- https://www.postgresql.org/docs/18/sql-alterpublication.html
- https://github.com/postgres/postgres/blob/master/src/test/regress/sql/publication.sql
- https://github.com/postgres/postgres/blob/master/src/test/regress/expected/publication.out

Therefore, the proposed live correction is:

1. In one explicit PostgreSQL transaction, drop the existing \`powersync\` publication.
2. Recreate \`powersync\` as \`FOR TABLE public.llp_test_records\`.
3. Assert the resulting catalog state before committing.
4. If any assertion fails, do not commit; terminate the failed transaction so PostgreSQL rolls it back.

The publication name remains \`powersync\`, avoiding a PowerSync config rename. The operation flags remain the PostgreSQL defaults, which match the observed current flags: INSERT, UPDATE, DELETE, and TRUNCATE enabled; \`pubviaroot=false\`.

This operation changes publication metadata only. It must not alter fixture rows, table schema, table owner, roles, grants, replication slots, storage database, or application configuration.

## 3. Authority boundary

This document is a proposed execution handoff, not approval to run it.

Claude may execute the task only after Lucas explicitly approves this exact document/task. Until then, Claude runs nothing.

Even after approval, this task does not authorize:

- any PowerSync, API, Caddy, PostgreSQL, or other container start/stop/restart/recreate;
- Docker image pull/build, package installation, downloads, or tool installation;
- any local repository edit, Git mutation, commit, push, PR, CI, merge, or deployment;
- any API, JWKS, token, or SDK request, including \`connect()\`;
- any SQL outside the exact catalog-only preflight, the single publication replacement transaction, and the specified postflight;
- any application-row or payload read;
- any role, password, secret, ownership, grant, table, schema, database, WAL, or replication-slot change;
- any automatic retry, cleanup, fallback, or repair.

If the task reader blocks any command or SQL section, Claude must stop and report that it cannot read the approved task. Do not work around the block by copying or rewriting commands into chat.

## 4. Exact preflight

Run from the existing repository root in WSL Ubuntu. Do not change directory state with branch operations or modify files.

### 4.1 Confirm the PostgreSQL container identity

Run:

~~~bash
postgres_id="$(docker compose -f infra/local/compose.yaml ps -q postgres)"
if [ -z "$postgres_id" ]; then
  echo "BLOCKED: PostgreSQL Compose container not found"
  exit 20
fi
docker inspect --format '{{.Id}} {{.Config.Image}} {{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} {{.RestartCount}}' "$postgres_id"
~~~

Compare the full container ID with the C1-A2 identity above. If it differs, stop before SQL and report \`NOT SAME RUNTIME\`. Do not update the expected identity based on inference.

### 4.2 Catalog-only read-only database preflight

Only after the full container ID matches, run:

~~~bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;

SELECT current_database() AS connected_database,
       current_user AS connected_role,
       current_setting('server_version') AS server_version,
       current_setting('wal_level') AS wal_level;

SELECT rolname, rolsuper, rolreplication, rolbypassrls
FROM pg_roles
WHERE rolname IN (current_user, 'llp_bootstrap', 'llp_app', 'powersync_source')
ORDER BY rolname;

SELECT pubname, pubowner::regrole::text AS owner,
       puballtables, pubinsert, pubupdate, pubdelete, pubtruncate,
       pubviaroot
FROM pg_publication
ORDER BY pubname;

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
ORDER BY pubname, schemaname, tablename;

SELECT n.nspname AS schema_name,
       c.relname AS table_name,
       pg_get_userbyid(c.relowner) AS table_owner,
       c.relkind,
       c.relispartition,
       c.relreplident
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relname = 'llp_test_records';

SELECT grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND table_name = 'llp_test_records'
  AND grantee = 'powersync_source'
ORDER BY privilege_type;

SELECT slot_name, plugin, slot_type, database, active
FROM pg_replication_slots
WHERE database = current_database()
  AND slot_type = 'logical'
ORDER BY slot_name;

SELECT pid, usename, application_name, client_addr, state
FROM pg_stat_replication
ORDER BY pid;

COMMIT;
SQL
~~~

Do not print environment values, passwords, connection strings, or \`.env\` contents. The command uses the existing container's \`POSTGRES_USER\` variable without displaying it.

### 4.3 Required preflight gates

Proceed to the mutation only if every condition below is established by the output:

1. \`current_database() = llp_app\`.
2. \`current_user = llp_bootstrap\`.
3. \`llp_bootstrap.rolsuper = true\`. This is required because the publication is owned by \`llp_bootstrap\`, while the target table is owned by \`llp_app\`.
4. \`wal_level = logical\`.
5. The only publication in \`llp_app\` is \`powersync\`.
6. Its owner is \`llp_bootstrap\`; \`puballtables=true\`; INSERT, UPDATE, DELETE, and TRUNCATE are true; \`pubviaroot=false\`.
7. Its current membership is exactly one row: \`public.llp_test_records\`.
8. The target table exists, owner is \`llp_app\`, \`relkind='r'\`, \`relispartition=false\`, and \`relreplident='f'\`.
9. \`powersync_source\` has exactly the existing SELECT grant on this table and no other table privilege.
10. There are no logical replication slots for \`llp_app\`.
11. \`pg_stat_replication\` returns zero rows.

If any gate fails, is ambiguous, or a query fails, stop without mutation and report the exact output/exit code. In particular, if any logical slot exists or any replication sender is active, do not drop/recreate the publication. A separate maintenance/quiescence plan and approval would be required; this task does not authorize stopping PowerSync or changing replication state.

## 5. Exact publication replacement transaction

Run this only after all preflight gates pass and Lucas has approved this task.

The transaction intentionally drops and recreates the same publication name. The DO block asserts the exact target state. If the DO block raises an exception, \`ON_ERROR_STOP\` terminates the psql session before COMMIT; the uncommitted transaction is rolled back by PostgreSQL.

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

Do not add \`IF EXISTS\`, automatic retry, \`ALTER PUBLICATION\`, grant changes, or any other SQL. If \`DROP\`, \`CREATE\`, or an assertion fails, stop and report. Do not attempt an alternative correction.

## 6. Independent postflight

After a successful commit, run the same catalog queries from Section 4.2 in a fresh \`BEGIN READ ONLY\` transaction, omitting the replication-slot query if it is not needed for verification. Confirm:

- \`powersync\` exists exactly once in \`llp_app\`;
- owner is \`llp_bootstrap\`;
- \`puballtables=false\`;
- INSERT, UPDATE, DELETE, and TRUNCATE are true;
- \`pubviaroot=false\`;
- \`pg_publication_tables\` contains exactly \`public.llp_test_records\`;
- table owner, replica identity, and \`powersync_source\` SELECT grant remain unchanged;
- no other publication or database was changed.

If postflight does not match exactly, stop and report. Do not recreate the old broad publication, issue a second mutation, restart services, or attempt an automatic rollback after commit. Any further correction requires a new plan and approval.

## 7. Expected impact and explicit non-impact

Expected change:
- Only the publication definition in database \`llp_app\` changes from \`FOR ALL TABLES\` to the explicit table \`public.llp_test_records\`.

Expected unchanged state:
- Publication name \`powersync\`.
- Publication owner \`llp_bootstrap\`.
- All four currently enabled DML operation flags.
- \`pubviaroot=false\`.
- Fixture table schema, owner, replica identity, rows, and indexes.
- \`powersync_source\` role and its existing SELECT grant.
- \`llp_powersync\` storage database and all other databases.
- PostgreSQL container, image, volumes, WAL settings, ports, network, and Compose configuration.

Potential operational impact:
- The publication definition is used by logical replication. This plan therefore stops if a logical replication slot or active replication sender is present. It does not attempt to refresh, drop, recreate, or otherwise manipulate a slot.
- No service restart is included. If PowerSync requires a restart or any further action to observe the corrected publication, stop and request a separate task.

## 8. Tracked bootstrap-script follow-up

The tracked file \`infra/local/postgres/init/10-local-init.sh\` still contains:

\`CREATE PUBLICATION powersync FOR ALL TABLES;\`

Changing the live database alone does not correct this tracked declaration. A future fresh PostgreSQL data directory could recreate the broad publication.

Do not edit this file as part of this task. GPT should prepare a separate remote-only repository change proposal replacing that declaration with the explicit single-table publication, and Lucas should approve that change separately. Do not re-run the initialization script against the existing persistent data directory.

## 9. Required result format

Return:

~~~text
LLP-PHASEC-C1-C-CORRECTIVE-001-RESULT

Status: PASS / PARTIAL / BLOCKED

1. Lucas approval reference for this exact task.
2. Full PostgreSQL container ID/image/state/health/restart count and comparison with C1-A2.
3. Preflight database identity, current role, wal_level, role attributes.
4. Exact preflight publication metadata and membership.
5. Target table owner/kind/partition/replica-identity metadata.
6. Existing powersync_source table grants.
7. Logical replication slot and pg_stat_replication results.
8. Whether every preflight gate passed.
9. If mutation was authorized and run: exact transaction result and exit code.
10. Independent postflight publication metadata/membership and exit code.
11. Any errors, skipped steps, or deviations.
12. Confirmation no application rows, payloads, secrets, passwords, tokens, or .env contents were read or printed.
13. Confirmation no role/grant/table/schema/database/slot changes, container lifecycle actions, image pulls, installs, API/JWKS/token requests, SDK connection, or Git mutation occurred.
14. Confirmation the tracked init script was not changed.
~~~

## 10. Stop conditions and next approval gate

Stop immediately if:
- Lucas has not explicitly approved this exact task;
- the repository root or Compose project cannot be identified without changing local state;
- the PostgreSQL container ID differs from the C1-A2 full ID;
- the database, role, publication owner, flags, membership, table metadata, or grant state differs from the exact preflight expectations;
- \`llp_bootstrap\` is not a superuser;
- any logical replication slot exists for \`llp_app\`;
- any active replication sender exists;
- any command/query fails or output is ambiguous;
- execution would require a container lifecycle operation, install, secret access, or an additional mutation.

A PASS means only that the live publication was narrowed and independently verified. It does not authorize C1-B, C1-D, C2, a service restart, or the separate bootstrap-script change.

**Claude runs nothing until Lucas explicitly approves this exact task.**
