# LLP-PHASEC-C1-A2-READONLY-001 — Publication Discrepancy Reconciliation

**Status:** Read-only investigation task. No mutation authority.  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Target branch:** `design/v0-plan-revision-2`

## Summary for Lucas

Reconcile the C0 report of zero publications with C1-A's discovery of a `powersync` publication marked `FOR ALL TABLES`.  
Identify the exact database context and fully inventory publication metadata and membership without reading application rows.  
This task permits catalog-only SQL and safe metadata inspection; it does not permit any database, container, configuration, filesystem, or Git mutation.  
C1-C remains blocked until Lucas reviews the result and approves a separate corrective plan.

## 1. Authority and execution boundary

This task is read-only. It is approved under the standing read-only inspection rule (Section 2.6), subject to all existing project operating rules.

Claude may:
- fetch/read this task and relevant prior C0/C1 task and result artifacts from the target branch;
- inspect the existing running local Compose project using read-only Docker metadata commands;
- run catalog-only PostgreSQL queries inside explicit read-only transactions;
- record command exit codes and output needed to establish database context and publication state.

Claude must not:
- create, alter, drop, refresh, or otherwise change any publication;
- execute DDL or DML, including temporary objects, role/grant changes, schema changes, or fixture writes;
- read application table rows or payloads;
- read or print secret values, connection strings, passwords, private keys, token material, or `.env` contents;
- install/download tools, pull/build images, start/stop/restart/recreate containers, or change networks/volumes;
- edit files, write a report into the repository, run Git mutations, create commits, push, open PRs, or run CI;
- make API/JWKS/token requests or use the PowerSync SDK / `connect()`;
- investigate the issuer-validation issue as part of this task. That remains a separate GPT-led public-source research track.

If a required database cannot be queried safely with existing tools/credentials, stop and report the limitation. Do not install tools or change access.

## 2. Required context to establish

1. Read the historical C0 result artifact/report if it exists in the repository or available handoff materials. Record the exact database name used by its publication query, if explicitly stated. Do not infer it from surrounding context.
2. Read `handoff/LLP-PHASEC-C1-A-READONLY-001.md` and the C1-A result supplied by Lucas. Confirm C1-A queried `llp_app` and observed:
   - publication `powersync`;
   - `puballtables = true`;
   - `pg_publication_tables` membership including `public.llp_test_records`.
3. Read the tracked `infra/local/compose.yaml` (or the exact Compose filename referenced by the project) only to establish the configured PostgreSQL service, database name, and safe service identifiers. Do not print interpolated environment values or secrets.
4. Do not assume C0 queried the wrong database. The reconciliation must distinguish established facts from hypotheses.

## 3. Runtime identity and safe metadata

From the existing WSL Ubuntu environment and repository root:

- Confirm the expected Compose project and uniquely identify the running PostgreSQL container using Compose labels.
- Record container ID, image tag/ID, state, health, and restart count.
- Confirm the PostgreSQL service is the same running container reported by C1-A (ID prefix `65b19fed98ab`) or explicitly report if it differs.
- Do not inspect environment values, logs, filesystem contents, or mounts for this task.
- Use existing `docker exec` and `psql`; do not install anything.

If the container is not uniquely identified, is not running, or differs from C1-A, stop before SQL and report the mismatch.

## 4. Database inventory (catalog only)

Use the existing PostgreSQL administrative identity already used by C1-A. Read only the non-secret database name needed to connect (expected `APP_DB_NAME=llp_app`) and standard PostgreSQL database identity. Do not display any environment values other than the database name.

First connect to `llp_app` and run one explicit read-only transaction:

```sql
BEGIN READ ONLY;

SELECT current_database() AS connected_database,
       current_user AS connected_role,
       inet_server_addr() AS server_address,
       inet_server_port() AS server_port,
       current_setting('server_version') AS server_version,
       current_setting('wal_level') AS wal_level;

SELECT datname, datallowconn, datistemplate
FROM pg_database
ORDER BY datname;

SELECT pubname, pubowner::regrole::text AS owner,
       puballtables, pubinsert, pubupdate, pubdelete, pubtruncate,
       pubviaroot
FROM pg_publication
ORDER BY pubname;

SELECT pubname, schemaname, tablename
FROM pg_publication_tables
ORDER BY pubname, schemaname, tablename;

COMMIT;
```

Then connect to the maintenance database `postgres` (only if it exists and allows connections) and run the same publication/catalog queries, replacing the first identity query with the same fields. Do not attempt other databases unless the C0 artifact explicitly identifies another database that is connectable with the existing administrative identity. If it does, query that database too, read-only, and record the reason.

Use a quoted heredoc so the SQL is passed literally. Example command pattern (adapt only container ID and database name after confirming them):

```bash
docker exec -i "$postgres_id" sh -lc 'exec psql -X -U "$POSTGRES_USER" -d "llp_app" -v ON_ERROR_STOP=1 -P pager=off' <<'SQL'
BEGIN READ ONLY;
SELECT current_database(), current_user, current_setting('server_version'), current_setting('wal_level');
SELECT pubname, pubowner::regrole::text, puballtables, pubinsert, pubupdate, pubdelete, pubtruncate, pubviaroot FROM pg_publication ORDER BY pubname;
SELECT pubname, schemaname, tablename FROM pg_publication_tables ORDER BY pubname, schemaname, tablename;
COMMIT;
SQL
```

The shell command above intentionally relies on the existing container's `POSTGRES_USER` environment variable without printing it. Do not echo the command after shell expansion. If this exact connection pattern fails, report the error and stop; do not improvise with credentials or expose secrets.

## 5. Publication-specific characterization

For each connectable database queried, report:

- `current_database()`;
- whether publication `powersync` exists;
- publication owner;
- `puballtables`;
- all publication flags (`pubinsert`, `pubupdate`, `pubdelete`, `pubtruncate`, `pubviaroot`);
- every row from `pg_publication_tables` for every publication, not just `powersync`;
- whether `public.llp_test_records` is included;
- whether other tables/schemas are included;
- whether the publication query was executed successfully and its exit code.

Do not query application rows, WAL contents, replication slots, or subscriber state. Do not create a replication connection.

## 6. Reconciliation rules

Compare the actual C1-A result with the new catalog observations and the historical C0 artifact:

- If C0 explicitly queried a different database and the current publication exists only in `llp_app`, report the database-scope explanation as established.
- If C0 explicitly queried `llp_app` and reported zero publications, while the same container/database currently reports `powersync`, classify the state difference as **UNEXPLAINED**. Do not speculate about who/what changed it.
- If the historical C0 artifact does not state its database or query, classify the historical discrepancy as **UNRESOLVED — insufficient C0 evidence**.
- If the container identity differs from C1-A, classify the comparison as **NOT SAME RUNTIME** and stop short of claiming a database state transition.
- If current publication state differs between `llp_app` and `postgres`, report the exact database-specific results. PostgreSQL publications are database-scoped; do not treat a publication in one database as present in another.
- If the current publication has `puballtables = true`, explicitly state that it is broader than the approved design's intended single-table publication.
- If any unexpected publication exists or any query fails, do not propose executing C1-C mutations in this task.

No root cause may be asserted without direct evidence.

## 7. Required result format

Return the following in Claude's response; do not write a repository report or make a commit:

```text
LLP-PHASEC-C1-A2-READONLY-001-RESULT

Status: PASS / PARTIAL / BLOCKED

1. Historical C0 artifact inspected (path/ref) and exact database context stated there, or missing.
2. C1-A PostgreSQL container identity compared with current identity.
3. Databases listed by pg_database (names and connection-allowed flags only).
4. For each database queried: current_database, publication list, owner, flags, full publication membership.
5. Exact result for llp_app and postgres, including command exit codes.
6. Reconciliation classification using Section 6.
7. Whether powersync is FOR ALL TABLES and the exact scope this implies.
8. Any errors, skipped queries, or deviations.
9. Confirmation no application rows/secrets were read and no state changed.
10. Confirmation no Git mutation, install, image pull, container lifecycle operation, API/JWKS/token request, or SDK connection occurred.
```

## 8. Stop conditions and next gate

Stop and report if:
- PostgreSQL container identity differs from C1-A or cannot be uniquely established;
- a database connection or catalog query fails;
- safe execution would require installing tools, changing credentials, or altering runtime state;
- any command would read application rows or secrets.

A PASS means only that the read-only reconciliation was completed. It does not authorize publication changes.

After the result, GPT will reconcile the evidence and publish a separate proposed C1-C corrective plan for Lucas's review. No publication mutation may occur without Lucas's explicit approval of that separate task. C1-B remains blocked independently until the issuer investigation proves PowerSync-side issuer enforcement and Lucas approves an implementation task.
