# PowerSync Web Acceptance Evaluation Plan
Work item: LLP-ARCH-015 — PowerSync acceptance evaluation plan

Evaluation ID: LLP-POWERSYNC-ACCEPT-001
Authorization: LLP-DEC-013
Date: 22/12/2026
Status: **Evaluation plan and browser test matrix approved; local execution tasks not approved**
Related: LLP-DEC-011, LLP-DEC-012, LLP-DEC-013, LLP-DEC-014, V0-002A, V0-002B, V0-006; OQ-013/OQ-014/OQ-016

## 1. Purpose

Determine whether the selected PowerSync Web SDK can meet the mandatory persistent offline-storage and synchronization requirements for the intended PWA use: browser access on PCs and phones, installed or not. This is a bounded technology acceptance evaluation, not product implementation or production-readiness certification.

## 2. Authorization and hard limits

LLP-DEC-013 authorizes the evaluation within these limits:
- synthetic/fabricated test data only; no real learner or personal data;
- isolated, local, non-production environment;
- no cloud resources, hosted PowerSync instance, paid service, production account or external learner-data flow;
- no CI or GitHub Actions;
- no product repository workspace, app code, production schema, migration or deployment;
- no identity vendor selection, hosting decision, account policy or final sync protocol.

**Local execution is not yet authorized.** Installing Node packages, PowerSync CLI, Docker images or browsers; creating/modifying local files; starting/stopping services; creating local databases/containers; and running browser automation require a separate exact task marked REQUIRES LUCAS APPROVAL. This document contains no command authorization.

## 3. Technical basis and known risks

Official PowerSync Web documentation confirms that a local-only database can be instantiated without calling connect(), allowing VFS/storage behavior to be tested independently from a sync service. The current VFS guidance says vfs:auto selects SimpleOpfsVFS when OPFS is available, but falls back to an in-memory database when OPFS is unavailable or web workers are disabled. The documentation recommends OPFSCoopSyncVFS for significant Safari usage, while also documenting a Safari issue where the database can fail to open after reload/navigation. Android, iOS and Safari disable shared-worker sync by default; VFS storage sharing and shared sync connections are separate concerns.

Full synchronization requires a PowerSync Service connected to a source database, bucket storage, client authentication and Sync Streams. Local self-hosting uses Docker and can run without cloud resources.

Consequences:
- prove the actual VFS selected at runtime; do not infer it from configuration;
- silent in-memory fallback is an automatic failure for durable offline support;
- IndexedDB is persistent but does not satisfy the explicitly selected OPFS-backed requirement without a new owner decision;
- Safari/iOS reload durability is a first-class risk, not an assumed pass;
- local-only storage tests and full service-sync tests are separate phases.

## 4. Evaluation hypotheses

| ID | Hypothesis | Required evidence |
|---|---|---|
| H-01 | Persistent OPFS-backed SQLite works in each proposed supported browser | Runtime VFS identification and OPFS storage evidence |
| H-02 | Committed local writes survive reload and browser/process restart | Synthetic row IDs and payload hashes before/after restart |
| H-03 | Offline writes remain durable and readable offline | Network disabled, local transaction, offline reopen, row integrity |
| H-04 | Unsupported/private/quota-failure environments are detected and never misreported as durable | Explicit capability/error state; no memory fallback success |
| H-05 | Self-hosted PowerSync syncs synthetic Postgres data to browser-local SQLite without cloud dependencies | Service/source/storage health, stream and client evidence |
| H-06 | Local mutations upload to an application-owned write API and are acknowledged only after server acceptance | Server audit records, upload queue and response evidence |
| H-07 | Transient failure, retry and duplicate delivery preserve idempotency | Stable IDs/keys; one accepted source fact after repeated upload |
| H-08 | Permanent rejection is surfaced and recoverable without silently discarding or blocking unrelated writes | Rejected-write ledger and recovery evidence |
| H-09 | Two synthetic learners/devices remain isolated | Cross-principal negative tests and stream/database inspection |
| H-10 | Multi-device changes converge without mutating append-only evidence | Source/client snapshots and immutable evidence IDs |
| H-11 | Schema/contract evolution does not delete or reinterpret local source facts | Before/after snapshots and explicit compatibility behavior |
| H-12 | Quota, eviction, private mode and browser lifecycle failures are explicit | Controlled failure tests and safe failure classification |

## 5. Proposed isolated test environment

All services remain on Lucas's machine or another explicitly approved isolated machine:
- disposable evaluation folder outside the existing project checkout;
- pinned PowerSync Web SDK version chosen at execution time and recorded exactly; the current npm listing surfaced 2.7.2 on 22/12/2026, but do not silently upgrade during a run;
- local Vite test harness used only for evaluation;
- synthetic PostgreSQL source database;
- separate local PostgreSQL bucket-storage database/schema as required by the selected self-hosted configuration;
- self-hosted PowerSync Service in Docker with local-only development credentials;
- minimal disposable write API validating synthetic records, enforcing test idempotency and recording accepted/rejected outcomes;
- Playwright/browser automation where reliable, supplemented by manual checks on physical mobile Safari/Chrome devices.

No service binds to a public interface. Use throwaway credentials. Any cleanup of test data/containers must be explicitly scoped in the approved task. No docker system prune, broad volume deletion or destructive cleanup.

## 6. Browser/device matrix

The project requirement is PC and phone browsers, installed or not. This browser/device matrix was approved by Lucas on 22/12/2026 under LLP-DEC-014 as an evaluation target only, not a final product support promise:

| Class | Browser candidate | Evaluation target | Main risk |
|---|---|---|---|
| Desktop PC | Chrome stable | Current stable at execution date, Windows | OPFS baseline, reload/restart, multi-tab |
| Desktop PC | Edge stable | Current stable at execution date, Windows | Chromium compatibility and storage lifecycle |
| Desktop PC | Firefox stable | Current stable at execution date, Windows | OPFS/VFS support and worker behavior |
| Phone | Safari on iOS | Current supported iOS release on physical device | OPFS lifecycle/reopen issue, background suspension, eviction |
| Phone | Chrome on Android | Current supported Android release on physical device | OPFS persistence, process suspension, worker behavior |

Record exact browser, engine, OS/build, device model/class, installed-vs-tab launch, private-vs-normal browsing and storage permission state. Normal browsing is the support baseline. Private browsing is a negative/failure-mode test, not assumed supported.

A browser class is not accepted merely because the SDK initializes. It must pass durability and recovery tests. If Safari/iOS cannot pass, report the limitation and ask Lucas whether to exclude that class, change the storage requirement or revisit the provider; do not silently substitute IndexedDB or memory.

## 7. Test phases and cases

### Phase A — Static/environment preflight

No local changes or installations. Record available versions and capabilities through a separately approved read-only inspection. Confirm no cloud endpoint or production credentials are configured.

### Phase B — Local OPFS persistence, no sync service

Use the documented local-only mode: instantiate the database but do not call connect(). This isolates VFS/storage behavior from PowerSync Service and backend behavior.

For each browser/device:
1. Verify OPFS and required worker capability.
2. Instantiate with an explicit OPFS VFS candidate; compare SimpleOpfsVFS, OPFSCoopSyncVFS where appropriate, and auto only as a diagnostic.
3. Record the actual VFS selected and confirm the database file exists in OPFS.
4. Insert synthetic records in a committed transaction; read them back and record deterministic hashes.
5. Reload and verify every row/hash.
6. Close the browser process, reopen the same origin and verify every row/hash.
7. Repeat with network disabled and a fresh browser process.
8. Test two tabs and concurrent reads/writes where supported; record locking/worker behavior.
9. Test private browsing, OPFS unavailable, storage permission denied and simulated quota failure. The app must expose a clear unavailable/error result; no memory fallback may be reported as durable success.
10. Repeat the durability sequence at least five times per browser/device class.

Pass criteria:
- 5/5 normal-mode persistence cycles retain all committed synthetic rows and hashes after reload and browser restart;
- runtime evidence confirms OPFS, not IndexedDB or memory;
- no unexplained database-open, corruption, locking or worker errors;
- unsupported/failure conditions are detected and do not claim durable offline operation;
- no data loss or silent reset after navigation/reload.

### Phase C — Local self-hosted synchronization

This phase requires separate local Docker/service/database execution approval. Use fabricated principals and records only.

1. Start a self-hosted PowerSync Service and isolated PostgreSQL source/bucket storage.
2. Configure minimum Sync Streams for two synthetic learner principals and two devices.
3. Use short-lived development JWTs with synthetic subjects/claims; no production identity integration.
4. Implement only a disposable evaluation write API, not product code. It validates synthetic mutations and enforces idempotency using stable record identity.
5. Connect the browser SDK, download synthetic records, then disable network.
6. Create local attempt/evidence records offline; close/reopen browser and verify queued mutations remain durable.
7. Reconnect; verify the API receives queued writes and server acceptance appears back in local state.
8. Inject transient 408/429/5xx failures; verify retry and no duplicate source facts.
9. Inject permanent validation/authorization rejection; verify the rejected item is surfaced and preserved for diagnosis/recovery, while unrelated valid work can progress according to the chosen queue design.
10. Deliver the same mutation repeatedly; verify one authoritative source fact and stable idempotency outcome.
11. Synchronize two devices for the same synthetic principal; verify convergence.
12. Attempt cross-principal reads/writes; verify download filtering and backend authorization reject unauthorized access.
13. Create concurrent conflicting mutable projections and append-only evidence; verify explicit policy and no generic last-write-wins for evidence.
14. Evolve a synthetic schema/contract version; verify compatibility failure is explicit and no source evidence is discarded or silently reinterpreted.
15. Restart local service and source/storage databases non-destructively; verify recovery and checkpoint behavior.

Pass criteria:
- accepted mutations appear once in authoritative PostgreSQL and converge to authorized clients;
- unauthorized/cross-principal data is never exposed or accepted;
- retries and duplicate delivery do not duplicate source facts;
- permanent rejection is observable and recoverable; no silent data loss;
- append-only evidence is never overwritten/deleted by sync conflict resolution;
- restart and schema-version tests preserve source data and report explicit compatibility state.

### Phase D — Consolidation and decision

Produce PASS / FAIL / NOT RUN for every hypothesis and browser class. Include exact tool/SDK/service/database/browser/OS versions, setup and test commands, output excerpts, logs, hashes, limitations and exit codes.

Result classification:
- **PASS:** all mandatory criteria met across every browser class proposed for support;
- **CONDITIONAL:** one or more browser classes or tests remain unsupported/unverified, with an explicit proposed support matrix and remediation;
- **FAIL:** data loss, silent fallback, cross-principal exposure, duplicate authoritative records, unrecoverable rejected writes, evidence mutation or unsafe schema evolution.

Do not average away a browser-class failure. A failed class cannot be claimed as supported under the selected OPFS durability requirement.

## 8. Stop conditions

Stop immediately and preserve evidence if any synthetic record is lost/corrupted; any client receives another principal's data; an unapproved cloud/remote endpoint is contacted; the SDK silently selects memory/IndexedDB while the test reports OPFS success; evidence is overwritten/deleted; rejected writes are silently discarded; or local service behavior requires a public port or cloud credentials.

Do not attempt broad cleanup or change browser flags/system configuration to force a pass without separate approval.

## 9. Deliverables

1. Environment inventory and exact versions.
2. Browser/device matrix with PASS/FAIL/NOT RUN.
3. OPFS persistence evidence and hashes.
4. Sync/retry/idempotency/rejection/isolation/convergence evidence.
5. Logs and exact commands/exit codes.
6. Findings and limitations, including Safari/iOS behavior.
7. Recommendation: accept PowerSync for the stated support matrix, remediate and retest, or return to Lucas with a fallback comparison.

## 10. Execution approval boundary

LLP-DEC-013 authorizes the bounded evaluation in principle. It does not authorize local installation, local file creation, container/database creation, service start/stop or browser automation.

A separate runner task must be submitted to Lucas for explicit approval before Phase B or C changes the machine. The task must list exact paths, commands, versions, expected side effects, cleanup scope and exit codes. Phase C must be separately approval-gated from Phase B because it creates local services and databases.

## 11. Sources

- [PowerSync JavaScript Web SDK](https://docs.powersync.com/client-sdks/reference/javascript-web) — local-only database, SDK initialization, upload queue and service connection.
- [PowerSync Web VFS and Multi-Tab Support](https://docs.powersync.com/client-sdks/reference/javascript-web-storage) — OPFS VFS selection, in-memory fallback, Safari guidance, private-browsing caveat and multi-tab behavior.
- [PowerSync Setup Guide](https://docs.powersync.com/intro/setup-guide) — local self-hosted setup and service connection requirements.
- [PowerSync Self-Hosted Instance Configuration](https://docs.powersync.com/configuration/powersync-service/self-hosted-instances) — source DB, bucket storage, authentication and Sync Streams requirements.

No external service is used by this plan; links are technical references only.