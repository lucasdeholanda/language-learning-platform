# LLP-POWERSYNC-LOCAL-002 — Phase C Plan

**Status:** Proposal for owner review; planning only. **Execution is not authorized.**  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Target branch:** `design/v0-plan-revision-2`  
**Planning base:** `5b42ef7d073cb6d178362b04ebc478105482205b`  
**Related:** LLP-DEC-011, LLP-DEC-013, LLP-DEC-014, LLP-DEC-015; `docs/architecture/powersync-acceptance-evaluation-plan.md`; `docs/operations/local-docker.md`; `handoff/LLP-HOST-005.md`

## 1. Purpose and authority

Phase C is the local, synthetic-data PowerSync synchronization evaluation defined in the approved acceptance-evaluation plan. It follows Phase B, which evaluated local browser storage without calling `connect()`.

The objective is to test whether the selected PowerSync Web SDK, self-hosted PowerSync Service, PostgreSQL source/bucket storage, and a disposable evaluation API can synchronize synthetic learner records safely and recoverably.

This is **not** product implementation, a production architecture decision, or permission to use real learner data.

Lucas approved the planning request only. This document authorizes no commands, installations, service starts/stops/restarts, container or database changes, port changes, browser automation, PowerSync connection, API implementation, Git operations beyond publishing this planning document, CI, PR, merge, deployment, or cloud activity. Every execution task and consequential operation requires its own explicit approval.

LLP-DEC-013 authorizes the bounded evaluation in principle, but explicitly requires separate approval for local execution. The existing local Docker scaffold's prior approval does not authorize this Phase C test suite.

## 2. Starting facts and constraints

### 2.1 Phase B result

Phase B was ruled **CONDITIONAL PASS**:

- Chrome SimpleOpfsVFS: five records survived a full Chrome close/reopen.
- Edge SimpleOpfsVFS: page-reload persistence observed; full process restart not confirmed, and the run deviated from scope.
- Firefox SimpleOpfsVFS: page-reload persistence observed; full process restart deferred.
- Coop and auto strategies, offline writes, multi-tab, private browsing, mobile browsers, quota failure, crash recovery, and sync were not run.
- The copy-output helper passed in Chrome only.

Phase C must not upgrade those results or infer that every browser class is supported. Use Chrome as the initial reference client for the first end-to-end sync slice. Expand to Edge/Firefox only under an approved matrix, and test mobile separately if those classes are proposed for support.

### 2.2 Local infrastructure baseline

The repository records that LOCAL-002 passed after the PowerSync image was changed to `journeyapps/powersync-service:1.32.2-next`. The documented local stack contains PostgreSQL, a health-only API placeholder, PowerSync Service, and Caddy; Caddy's machine-specific loopback endpoint is `127.0.0.1:8201`. PostgreSQL and PowerSync have no directly published host ports. Three named volumes and one project network were reported.

These are **last documented facts, not a live status check**. This plan does not assume the containers are currently running or healthy.

The API placeholder only implements `GET /health`; it does not accept evidence writes and has no real identity/JWKS issuer. The configured JWKS issuer remains unresolved. The existing `infra/local/.env`, volumes, containers, network, and port override are machine-local state and must be preserved.

### 2.3 Fixed safety boundaries

- Fabricated principals, devices, attempts, and evidence only. No real learner, reviewer, account, or personal data.
- Local services only. No public endpoint, cloud resource, paid service, production identity provider, or external data flow.
- No production API, product schema, or application code. The API is disposable evaluation code.
- No generic last-write-wins policy for append-only evidence.
- No silent memory/IndexedDB fallback represented as durable OPFS success.
- No destructive database/volume cleanup. No `docker compose down -v`, volume prune, system prune, or credential regeneration.
- Keep the existing host port at 8201 and all service bindings loopback/private. No port change is part of this plan.
- Do not upgrade the recorded SDK, service, database, Node, Docker, or browser versions as part of the evaluation. Record exact versions at execution time; any version change needs separate approval.
- Do not connect the Phase B scratch harness to PowerSync. Phase C needs a separate, explicitly identified evaluation client/harness.

## 3. Recommended execution shape

Use small, independently approved tasks with stop points. Do not issue one broad task that allows the runner to debug or redesign the system.

| Stage | Proposed task | Purpose | Gate |
|---|---|---|---|
| C0 | Read-only readiness and configuration inventory | Establish actual local state and identify exact service/API/JWKS wiring | Separate read-only task approval |
| C1 | Disposable synthetic identity and evaluation API | Provide short-lived synthetic JWTs, JWKS, and an idempotent write receiver | Design review, then exact execution approval |
| C2 | Minimal PowerSync connection and initial download | Connect one browser client and verify principal-scoped initial data | C0/C1 pass and explicit approval |
| C3 | Offline queue, restart, reconnect and retry | Prove local durability and safe upload behavior | C2 pass and explicit approval |
| C4 | Idempotency, rejection, isolation and two-device convergence | Exercise correctness/security invariants | C3 pass and explicit approval |
| C5 | Conflict, schema evolution and service recovery | Verify append-only history, compatibility and non-destructive recovery | C4 pass and explicit approval |
| C6 | Evidence consolidation and owner decision | Classify every criterion and recommend accept/remediate/fail | No new probes; report only |

Each task must have its own exact paths, commands, versions, timeouts, expected exit codes, allowed network destinations, side effects, stop conditions, and cleanup policy. Claude remains runner only and must stop on deviations.

## 4. C0 — Read-only readiness inventory

Before any service mutation, an approved read-only task should record:

1. Whether the existing Docker services are running; container names, image tags/digests, health, restart state, and project network.
2. The actual PowerSync Service version and effective configuration, with secrets redacted.
3. PostgreSQL version, database names, existing synthetic fixture tables/publications, and whether the expected source and bucket databases are healthy.
4. Caddy's current loopback binding and routes, without changing the port or configuration.
5. The exact current API placeholder behavior and the unresolved JWKS configuration.
6. Existing volumes and whether they contain data that must be preserved.
7. Available local disk space and Docker resource limits.
8. Exact browser, Node, npm, Docker, Compose, PostgreSQL, PowerSync Service, and `@powersync/web` versions.

**Stop conditions:** any unexpected service, unfamiliar volume/data, unhealthy dependency, remote endpoint, secret exposure risk, or need to recreate/reinitialize a database. Do not repair it in C0.

C0 must not print secret values or copy `.env` contents into reports. A missing or invalid local secret file must be reported, not regenerated.

## 5. C1 — Disposable synthetic identity and API

### 5.1 Identity model

**Proposal:** use two fixed synthetic principals, for example `learner-alpha` and `learner-beta`, and two separately identified synthetic devices per principal. These identifiers must be unmistakably fabricated and must not reuse real account IDs.

Use a disposable local signing key and short-lived development JWTs. The issuer must expose a local JWKS document that the PowerSync Service can retrieve on its private network. The evaluation API must verify the same issuer, signature, expiry, audience, and subject. Do not use a real identity vendor or a production secret.

The signing algorithm, issuer/audience strings, claim names, key rotation behavior, and exact PowerSync Service configuration must be checked against the recorded `1.32.2-next` service version before implementation. This plan intentionally does not guess a configuration schema. Use an asymmetric algorithm supported by that service version; keep the private key out of the repository and reports.

### 5.2 Evaluation API

**Proposal:** create a disposable API isolated from product code. It should provide only the minimum endpoints required for the test:

- A health/readiness endpoint with no secret output.
- A synthetic token-minting mechanism for the two fixed test principals, available only through the local test boundary.
- A JWKS endpoint for PowerSync Service token verification.
- A write receiver used by the SDK upload callback.

The write receiver must:
- Verify the JWT and derive the principal from its verified subject; never trust a client-supplied principal as authority.
- Validate a strict allowlist of synthetic record fields and sizes.
- Enforce ownership: a principal can write only records belonging to itself.
- Require a stable client-generated record ID and an idempotency key.
- Persist the accepted source fact and idempotency outcome in one PostgreSQL transaction.
- Treat the same key and same canonical payload as an idempotent repeat.
- Reject the same key with a different payload as a conflict; never overwrite the original fact.
- Return explicit accepted/rejected outcomes without leaking another principal's records.

The API must not become a general-purpose product backend. No registration, password, billing, user management, analytics, or arbitrary SQL endpoint.

### 5.3 Temporary deployment boundary

**Proposal:** keep the evaluation API disposable and separate from the health-only placeholder. Prefer a temporary service/container on the existing private Docker network, with no direct host-published port. Browser access to the required test endpoints should use the existing loopback Caddy boundary on port 8201, with a temporary route/configuration mechanism that does not modify tracked product configuration.

The exact routing mechanism is an execution-time design check. If it requires a port change, public/LAN binding, replacement of persistent configuration, destructive recreation, or changes to the existing stack that cannot be safely isolated, stop and return for a decision. Do not improvise an alternate topology.

## 6. C2 — Minimal authenticated synchronization slice

Start with one browser (Chrome) and one synthetic principal before adding complexity.

1. Open the separate evaluation client on the approved loopback origin.
2. Obtain a short-lived token for `learner-alpha`.
3. Initialize the selected PowerSync Web SDK version and connect to the local PowerSync Service.
4. Verify the client receives only the rows allowed by its Sync Stream.
5. Repeat with `learner-beta`; verify it receives only its own rows.
6. Record the exact downloaded IDs, principal, stream/config version, timestamps, and deterministic content hashes.
7. Disconnect and reconnect normally; verify the initial dataset remains correct and no duplicate source facts appear.

Do not call `connect()` until C0/C1 are complete and the dedicated C2 task is explicitly approved. The Phase B harness must remain separate and unchanged.

**Acceptance:** both principals authenticate; each receives only its own synthetic fixture rows; unauthorized rows are absent; service/API logs agree with the client observations; no production or external endpoint is contacted.

## 7. C3 — Offline queue, durability, reconnect and retry

For the reference browser:

1. Complete an authenticated initial sync while online.
2. Disable network using the browser's built-in offline control.
3. Create synthetic attempt/evidence records with stable IDs through the local client.
4. Verify local reads immediately show the new records.
5. Close and reopen the browser normally; verify local records and pending upload state remain.
6. Restore network and reconnect.
7. Verify the API accepts the queued mutations and the accepted state is downloaded/visible locally.
8. Inject controlled transient HTTP failures (408, 429, and selected 5xx) at the evaluation API boundary.
9. Verify retry behavior, eventual acceptance, and exactly one authoritative source fact per stable record ID.

The exact method for injecting failures and the SDK's retry/queue semantics must be confirmed before the runner task is written. Do not manipulate the production-like PowerSync service or use external network fault tools.

**Acceptance:** offline writes survive the tested restart; queued work is not silently lost; transient failures eventually recover; retries do not create duplicate source facts.

Phase B did not test offline durability. C3 must report this as a new independent result, not assume it from the Phase B local-only tests.

## 8. C4 — Idempotency, rejection, isolation and convergence

Use deterministic fixtures and record every request/response correlation ID.

| Test | Procedure | Required result |
|---|---|---|
| Duplicate delivery | Submit the same record/key/payload repeatedly, including after retry | One authoritative source fact; stable idempotent response |
| Key collision | Reuse an existing key with a different payload | Explicit conflict; original fact unchanged |
| Invalid record | Submit malformed or unsupported fields | Explicit validation rejection; no partial write |
| Expired/invalid token | Submit without a valid token | Rejected; no source mutation |
| Cross-principal write | Token for alpha attempts beta-owned record | Rejected; no source mutation |
| Cross-principal read | Alpha queries/downloads beta fixture | No beta data disclosed |
| Two devices, one principal | Sync device A's accepted records to device B | Both converge to the same authorized source state |
| Two principals | Repeat device convergence for beta | No cross-principal leakage |

Test two-device convergence sequentially first. Concurrent writes should be a separate test after deterministic behavior is established.

For permanent rejection, the exact SDK upload callback contract must be checked. The evaluation must distinguish transient failures (retry) from permanent validation/authorization failures (surface and preserve for diagnosis/recovery). If the SDK's queue behavior cannot safely represent this distinction without discarding a mutation, stop and report; do not invent a client-side queue workaround.

## 9. C5 — Evidence immutability, conflicts, schema and recovery

### 9.1 Evidence and conflicts

The test record is append-only. Use a unique immutable record ID and principal ownership. A duplicate identical fact is idempotent; a different payload under the same ID is a conflict. Do not implement mutable learner profile state or a generic last-write-wins example merely to demonstrate conflict handling.

If a mutable projection is needed to test conflict behavior, it must be a separate synthetic fixture, with an explicitly documented conflict policy. It must not overwrite source evidence.

### 9.2 Schema evolution

Use two explicitly versioned synthetic schema/contract revisions. Test a compatible additive change first, then an intentionally incompatible version. Verify clients/services report compatibility state clearly and no source evidence is silently dropped, rewritten, or reinterpreted.

Do not modify existing persistent database schemas or run destructive migrations. Use a separately named evaluation schema/table or a fresh, isolated test database only if its creation is explicitly approved.

### 9.3 Service and database restart

After accepted data exists, perform only the specifically approved non-destructive restart sequence. Verify:
- PostgreSQL source facts and idempotency records remain.
- PowerSync resumes from its checkpoint or performs a documented safe resync.
- Clients converge without duplicate facts.
- No pending client mutation disappears.
- Logs identify any replay or recovery behavior.

Do not restart or recreate persistent services as part of an unrelated test. No volume deletion or database reinitialization is allowed.

## 10. Browser support and test matrix

Phase B evidence supports a conditional desktop storage statement, not blanket browser support. Proposed order:

1. **Reference integration:** Chrome on the same Windows environment, using the exact browser and SDK versions recorded at execution.
2. **Additional desktop clients:** Edge and Firefox only after the owner approves their inclusion and the remaining Phase B durability gaps are either tested or explicitly accepted as unsupported/conditional.
3. **Mobile:** iOS Safari and Android Chrome require physical-device evaluation and a separate task. They are not covered by the current desktop Docker/loopback test.
4. **Private browsing, quota exhaustion, crash recovery, multi-tab, and concurrent writes:** separate risk-focused cases; do not bundle them into the first integration slice.

The final support matrix must name supported browser/device classes and exact tested versions. An untested class is not supported by implication.

## 11. Stop conditions

Stop immediately, preserve all evidence and report to GPT if:

- Any real or potentially identifying learner data enters the test.
- A client receives another principal's data.
- A token is accepted after expiry or without the required signature/audience/issuer.
- A mutation is lost, silently discarded, duplicated as a source fact, or overwritten.
- An append-only evidence record is updated/deleted by conflict resolution.
- A permanent rejection cannot be surfaced without losing the queued record.
- The service contacts a non-local endpoint or requires cloud credentials.
- Any service needs a public/LAN binding or a host port change.
- The test would require deleting/recreating an existing volume, regenerating credentials, or changing persistent local configuration outside its approved scope.
- A command, package, image, version, file path, or side effect differs from the approved task.

No independent retry, repair, fallback provider selection, or cleanup.

## 12. Phase C completion criteria and final ruling

Report every test as **PASS**, **FAIL**, **INCONCLUSIVE**, **DEFERRED**, or **NOT RUN**, with exact evidence. Overall result uses the acceptance plan's classifications:

- **PASS:** all mandatory criteria pass for every browser/device class proposed for support.
- **CONDITIONAL:** one or more tests/classes remain unverified or unsupported, with a precise support matrix and remediation/limitation.
- **FAIL:** data loss, silent fallback, cross-principal exposure, duplicate authoritative records, unrecoverable rejected writes, evidence mutation, or unsafe schema evolution.

The report must include:
- Exact service, image, SDK, database, Node, browser and OS versions.
- Starting and ending service/container state.
- Exact commands, exit codes, and approved task IDs.
- Redacted configuration identifiers (never secret values).
- Synthetic principal/device/record counts and stable IDs.
- API and PowerSync log excerpts with correlation IDs.
- Client-side queue and persistence observations.
- PostgreSQL source facts and idempotency outcomes.
- Per-test result and any deviations.
- Browser support matrix and explicit limitations.
- Confirmation that all volumes, browser data and local configuration were preserved.

A PASS only establishes the bounded synthetic evaluation. It does not authorize product implementation, real learner data, a pilot, hosting, or deployment. A CONDITIONAL result returns to Lucas for a support-matrix/remediation decision. A FAIL returns to Lucas for remediation-versus-fallback review; no provider substitution is automatic.

## 13. Decisions and confirmations required from Lucas

The plan uses recommended defaults below to keep the next discussion bounded. These are proposals, not decisions.

| ID | Owner decision | Recommended default | Why it matters |
|---|---|---|---|
| C-D1 | Initial Phase C browser scope | Chrome only for the first end-to-end slice; Edge/Firefox later as separate approved matrix items | Phase B's cross-browser restart evidence is incomplete |
| C-D2 | Synthetic principal/device fixture | Two principals, two devices each | Minimum useful isolation and convergence test |
| C-D3 | Temporary API/routing approach | Disposable API on private Docker network, reached through existing Caddy loopback route on 8201; no new host port | Avoids modifying product code or exposing services |
| C-D4 | Existing Docker state | Preserve current volumes and stack; no reset/recreate; stop if a fresh isolated DB cannot be created additively | Protects prior local work and synthetic state |
| C-D5 | Evaluation failure injection | Deterministic API-level responses for 408/429/5xx and permanent 4xx | Reproducible without external services |
| C-D6 | Schema evolution scope | Additive-compatible then explicit incompatible version, in isolated test schema | Tests compatibility without risking existing data |
| C-D7 | Mobile scope | Defer iOS Safari and Android Chrome to separate physical-device tasks | Current environment is desktop-only |
| C-D8 | Phase C final acceptance | Require all mandatory sync/security invariants; browser support is conditional per tested class | Prevents a broad pass claim from a narrow run |

Lucas also needs to confirm whether the plan's temporary API/routing proposal is acceptable in principle. If not, the architecture should be revised before any runner task is drafted.

## 14. Explicitly out of scope

- Product implementation of V0-008 or any other V0 ticket.
- Resolving all of OQ-013 or OQ-014 through a synthetic test.
- Selecting an identity provider, hosting provider, region, or production authentication model.
- Real learner accounts/data, user registration, consent collection, or pilot participation.
- Changes to the existing Phase B scratch harness or browser records.
- New packages/images/versions without separate approval.
- Git branch changes, merges, PRs, CI/GitHub Actions, deployment, or cloud services.
- Cleanup of existing containers, volumes, networks, credentials, scratch directories, or browser storage.

---

**Current state:** plan published for review only. Claude has no task from this document. The next step is Lucas's review of Section 13; only after that should GPT prepare a separate, exact C0 runner task for approval.
