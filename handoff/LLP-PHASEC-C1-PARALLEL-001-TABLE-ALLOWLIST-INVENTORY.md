# LLP-PHASEC-C1-PARALLEL-001 — Read-only MVP sync-table inventory

**Status:** READ-ONLY — AUTHORIZED UNDER STANDING ORDER  
**Repository:** lucasdeholanda/language-learning-platform  
**Target branch:** design/v0-plan-revision-2  
**Purpose:** Gather database catalog metadata and tracked schema/bootstrap definitions to prepare a candidate MVP synchronization-table allowlist.  
**Decision status:** Inventory only; no table is approved for synchronization by this task.

## Summary for Lucas

This task inventories the local evaluation database's table and schema metadata to inform a future MVP sync-table allowlist.
It reads PostgreSQL catalogs and tracked schema/bootstrap files only; it does not read application rows or payloads.
It makes no database, publication, replication-slot, WAL, PowerSync, container, or repository changes.
The output is evidence for GPT to classify candidate tables; Lucas approval and the authenticated sync contract remain required before any publication change.

## 1. Objective and decision boundary

Produce a complete, evidence-backed inventory of non-system schemas, tables/partitioned tables/views, columns, keys/constraints, indexes, row-level-security flags, relevant grants, and current publication membership in the local synthetic evaluation database.

The inventory is intended to answer:
- Which tables exist in the application/source database?
- What does each table appear to represent, based on names, column names/types, constraints, and tracked schema definitions?
- Which tables are learner-owned, shared content, reference/configuration, operational, or evaluation-only?
- Which tables plausibly need offline availability or learner-originated writes?
- What ownership/filtering key and privacy implications would need to be addressed before synchronization?
- Which tables should be considered for MVP, deferred, or excluded?

This task does **not** decide the allowlist. The current llp_test_records fixture is evaluation-only evidence, not an approved product sync contract. The current broad publication is not evidence that every table should be synchronized.

## 2. Preconditions and execution environment

Run only from the existing canonical checkout in WSL Ubuntu, at the repository root.

- Required branch: design/v0-plan-revision-2.
- Do not switch branches, fetch, pull, checkout, reset, stash, clean, or otherwise change Git state.
- A different local HEAD from the remote branch is not by itself a stop condition; report the exact local HEAD. Do not advance the checkout.
- If the branch is not exactly design/v0-plan-revision-2, stop before Command 2.
- Preserve all pre-existing tracked/untracked changes, including line-ending-only status output.
- Use only the commands below. No retries or substitute commands.
- If any command is unreadable, fails, or returns unexpected state, stop and report exact output and exit code.

## 3. Exact commands — read-only

Capture the exact output and exit code for each command separately.

### Command 1 — repository identity and local state

~~~bash
printf '%s\n' '=== REPOSITORY IDENTITY ==='
pwd
git rev-parse --show-toplevel
git branch --show-current
git rev-parse HEAD
git status --short
~~~

Confirm the repository root is the expected language-learning-platform checkout and branch is exactly design/v0-plan-revision-2. If the branch differs, stop. Report HEAD and status exactly; do not attempt to clean or normalize anything.

### Command 2 — identify the existing PostgreSQL Compose container

~~~bash
set -eu
printf '%s\n' '=== EXISTING POSTGRES COMPOSE CONTAINER ==='
postgres_id="$(docker compose -f infra/local/compose.yaml ps -q postgres)"
if [ -z "$postgres_id" ]; then
  printf '%s\n' 'BLOCKED: no existing PostgreSQL Compose container ID'
  exit 20
fi
printf 'container_id=%s\n' "$postgres_id"
docker inspect --format 'container={{.Id}} image={{.Config.Image}} image_id={{.Image}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} restart_count={{.RestartCount}}' "$postgres_id"
~~~

The container must already be running and healthy. If absent, stopped, unhealthy, or unexpected, stop. Do not start, restart, recreate, pull, or otherwise operate containers. Do not inspect environment variables, command arguments, mounts, logs, or secret-bearing labels.

### Command 3 — read-only PostgreSQL catalog inventory

Run this exact command. It executes catalog-only SELECT statements in an explicitly read-only transaction. It does not select from application tables.

~~~bash
set -eu
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d llp_app -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;

SELECT current_database() AS database_name,
       current_user AS connected_role,
       current_setting('server_version') AS server_version,
       current_setting('transaction_read_only') AS transaction_read_only;

-- User-defined schemas and relations; no application rows are read.
SELECT n.nspname AS schema_name,
       c.relname AS relation_name,
       CASE c.relkind
         WHEN 'r' THEN 'table'
         WHEN 'p' THEN 'partitioned_table'
         WHEN 'v' THEN 'view'
         WHEN 'm' THEN 'materialized_view'
         WHEN 'f' THEN 'foreign_table'
         ELSE c.relkind::text
       END AS relation_type,
       pg_get_userbyid(c.relowner) AS owner,
       c.reltuples::bigint AS estimated_rows,
       c.relrowsecurity AS row_level_security_enabled,
       c.relforcerowsecurity AS row_level_security_forced,
       c.relpersistence AS persistence
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
ORDER BY n.nspname, c.relname;

-- Column names/types/nullability/default/generated/identity metadata only.
SELECT table_schema,
       table_name,
       ordinal_position,
       column_name,
       data_type,
       udt_schema,
       udt_name,
       is_nullable,
       column_default,
       is_generated,
       is_identity
FROM information_schema.columns
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_schema NOT LIKE 'pg_toast%'
ORDER BY table_schema, table_name, ordinal_position;

-- Primary, unique, foreign-key and check constraints; definitions contain schema metadata only.
SELECT n.nspname AS schema_name,
       c.relname AS relation_name,
       con.conname AS constraint_name,
       CASE con.contype
         WHEN 'p' THEN 'primary_key'
         WHEN 'u' THEN 'unique'
         WHEN 'f' THEN 'foreign_key'
         WHEN 'c' THEN 'check'
         WHEN 'x' THEN 'exclusion'
         ELSE con.contype::text
       END AS constraint_type,
       pg_get_constraintdef(con.oid, true) AS definition
FROM pg_constraint con
JOIN pg_class c ON c.oid = con.conrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
ORDER BY n.nspname, c.relname, con.conname;

-- Index definitions and validity; no table contents.
SELECT schemaname AS schema_name,
       tablename AS relation_name,
       indexname,
       indexdef
FROM pg_indexes
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
  AND schemaname NOT LIKE 'pg_toast%'
ORDER BY schemaname, tablename, indexname;

-- Grants for the known PowerSync source role and application role, if present.
SELECT grantee,
       table_schema,
       table_name,
       privilege_type,
       is_grantable
FROM information_schema.role_table_grants
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
  AND table_schema NOT LIKE 'pg_toast%'
  AND grantee IN ('powersync_source', 'llp_app')
ORDER BY grantee, table_schema, table_name, privilege_type;

-- RLS policy metadata only; policy expressions may identify ownership/filter columns.
SELECT schemaname AS schema_name,
       tablename AS relation_name,
       policyname,
       permissive,
       roles,
       cmd,
       qual,
       with_check
FROM pg_policies
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
  AND schemaname NOT LIKE 'pg_toast%'
ORDER BY schemaname, tablename, policyname;

-- Existing publication definition and membership; read-only inspection only.
SELECT pubname,
       pubowner::regrole::text AS owner,
       puballtables,
       pubinsert,
       pubupdate,
       pubdelete,
       pubtruncate,
       pubviaroot
FROM pg_publication
ORDER BY pubname;

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
ORDER BY pubname, schemaname, tablename;

COMMIT;
SQL
~~~

Required interpretation:
- transaction_read_only must report on.
- If the database is not llp_app, or the query fails, stop.
- Estimated row counts are planner estimates, not exact counts.
- Do not query application rows, sample records, JSON payloads, user content, or actual learner data.
- Do not query secrets, environment variables, connection strings, credentials, tokens, or PowerSync configuration.
- If output includes unexpected sensitive values in catalog definitions, do not repeat them in the report; identify the affected field and redact it.

### Command 4 — inspect tracked schema/bootstrap definitions

~~~bash
printf '%s\n' '=== TRACKED LOCAL DATABASE SCHEMA FILES ==='
git ls-files 'infra/local/postgres/**' 'infra/local/powersync/**' 'infra/local/compose.yaml'
printf '%s\n' '=== DATABASE INITIALIZATION SCRIPT ==='
sed -n '1,240p' infra/local/postgres/init/10-local-init.sh
~~~

This reads tracked file names and the initialization script only. If the script path is absent, report that fact and stop; do not search for or inspect ignored .env files or untracked secret-bearing files. Do not execute the script. Do not print .env, PowerSync config, or credentials.

### Command 5 — inspect relevant tracked application schema/migration paths

~~~bash
printf '%s\n' '=== TRACKED DATABASE/MIGRATION/SCHEMA PATHS ==='
git ls-files | grep -Ei '(^|/)(migrations?|schema|schemas|database|db)(/|\\.|$)|\\.(sql|prisma)$' || true
~~~

This lists tracked paths only; it does not read file contents. Do not broaden the search to ignored files, generated output, build artifacts, dependencies, or local secrets.

## 4. Strict prohibitions

Only Commands 1–5 are authorized. This task authorizes no side effects.

Absolutely prohibited:
- Any INSERT, UPDATE, DELETE, TRUNCATE, DDL, GRANT, REVOKE, transaction other than the read-only catalog transaction, or SQL function with side effects.
- Any publication create/drop/alter or membership change.
- Any replication-slot inspection beyond the publication metadata shown above, and especially no slot manipulation.
- Any WAL setting inspection/change or WAL retention operation.
- Any PowerSync configuration, authentication, JWKS, token, issuer, provider, or client operation.
- Any Docker start/stop/restart/recreate/rm/down/up/pull/build/run/create/exec other than the exact read-only docker exec in Command 3.
- Any container log, environment, secret, credential, token, password, private key, connection string, application row, or payload access.
- Any package installation, download, network request, CI, GitHub Actions, deployment, or application build/test.
- Any local file edit, generated file, scratch file, Git write, commit, push, branch change, or working-tree cleanup.
- Any modification of the PostgreSQL publication, replication slot, WAL setting, or any container.

Do not retry or substitute commands. If a command fails, stop and report.

## 5. Required result format

Return exactly this report structure, filling in observed facts and marking unavailable items unknown:

~~~text
LLP-PHASEC-C1-PARALLEL-001-RESULT

Status: PASS / PARTIAL / BLOCKED

1. Repository root, branch, local HEAD, and git status.
2. PostgreSQL container ID, image/image ID, state, health, restart count.
3. Database name, server version, connected role, read-only transaction confirmation.
4. Relation inventory: schema, relation, type, owner, estimated rows, RLS flags.
5. Column inventory: relation, columns, types, nullability, identity/generated/default metadata.
6. Primary/unique/foreign-key/check constraints.
7. Index inventory.
8. Grants for powersync_source and llp_app.
9. RLS policy metadata.
10. Existing publication metadata and membership.
11. Tracked schema/bootstrap paths and relevant initialization-script findings.
12. Commands not run and reasons.
13. Confirmation: no application rows/payloads/secrets read; no SQL or repository writes; no publication/slot/WAL/container/config changes; no installs/downloads/network/CI/deployment.
14. Unexpected output, redactions, or environmental limitations.

Do not recommend or apply a table list. GPT will classify the evidence into a candidate allowlist and identify unresolved ownership, privacy, offline, and authorization questions.
~~~

## 6. Stop conditions and next gate

Stop immediately if the required branch is not checked out, the PostgreSQL container is absent/not healthy, the database identity is unexpected, the read-only transaction is not confirmed, any command fails, or any output suggests a write or unexpected side effect.

The result is an inventory only. GPT will map each relation against the MVP learning/domain model and the approved offline-first requirements, then produce a candidate allowlist with explicit rationale and exclusions. Lucas must approve the exact allowlist, and the authenticated sync/authorization contract must be resolved, before any separate publication-maintenance task can be considered.

**This task does not authorize publication changes, slot operations, WAL changes, container lifecycle actions, or any other mutation.**
