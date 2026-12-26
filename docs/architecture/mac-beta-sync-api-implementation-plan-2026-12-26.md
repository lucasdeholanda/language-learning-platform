# Mac Beta Sync API — Architect-Approved Implementation Plan (Proposal for Lucas Approval)

**Date:** 26/12/2026  
**Status:** Architecture-approved bounded implementation plan; Lucas approval required before Claude adopts/changes the untracked prototype.  
**Authority:** LLP-DEC-018; AGENTS.md application-code gate.  
**Scope:** A private, synthetic-data-only MVP on MacBook M1, Node.js/Fastify API, PostgreSQL and a local-first PWA. Tailscale-only access and Mac downtime are accepted. Daily encrypted off-device backups and periodic restore drills are approved as policy, but their provider/credentials/configuration remain unselected.  
**Not in scope:** PowerSync, Cloudflare/D1 implementation, public internet exposure, real personal learner data, payments, production availability, or broad product feature completion.

## 1. Executive plan

Use the Claude-created `apps/sync-api` skeleton as an untrusted prototype to inspect and reconcile—not as automatically approved implementation. Preserve it in place. GPT reviews the exact source and tests before authorizing any code to be retained as the baseline. Claude implements only the approved plan and reports exact diffs/results; Lucas approves owner decisions and dangerous operations.

The first MVP milestone is deliberately narrow: an invited test principal can authenticate, create and synchronize synthetic learner records from one supported browser, lose connectivity, continue locally, reconnect, and recover correctly after API/database restart and backup restore. It is not a general production identity platform.

## 2. Architecture and fixed constraints

- **Host:** MacBook M1, 8 GB RAM; downtime is accepted for the small beta.
- **Reachability:** Tailscale-only; no router port-forwarding, public API exposure or Funnel.
- **TLS:** PWA must be served in a browser secure context. Prefer Tailscale HTTPS/Serve if its certificate and browser behavior are verified; do not assume that a tailnet HTTP URL is sufficient.
- **API:** Node.js 26 LTS, TypeScript, Fastify 5, application-owned modular monolith.
- **Database:** PostgreSQL 18.x; no PowerSync subscriber, bucket database or logical-replication dependency.
- **Auth:** API-owned issuer is the recommended closed-beta approach, pending Lucas approval of the account/invitation model. Use EdDSA access JWTs and strict verification on every protected route.
- **Sync:** per-record idempotent push, durable transactional receipts, ordered per-learner change feed, scope-bound opaque pull cursors, tombstones, explicit conflicts.
- **Client:** React/TypeScript/Vite PWA; IndexedDB is the initial pragmatic browser persistence candidate from the prototype, but it is not approved as durable until browser/restart/quota tests pass. Keep in-memory storage test-only.
- **Data:** synthetic/non-personal only until OQ-014 is approved.
- **Backups:** daily encrypted off-Mac backups and periodic restore drills; destination, key ownership, retention and operator still require design/owner selection.

## 3. Authentication and identity decision proposal

**Recommendation:** For this closed beta, let the application API issue its own access tokens rather than introduce an external identity provider solely to obtain JWTs. This removes the external issuer dependency, but it means the application owns account security and recovery.

### Token profile

- Use a stable configured issuer identifier, not a value derived from the incoming Host header. Prefer a stable issuer URI independent of the Mac hostname so moving to a VPS does not invalidate the identity namespace.
- Use a fixed configured audience, EdDSA/Ed25519 only, `typ=at+jwt`, short-lived access tokens (15 minutes proposed), `sub`, `iat`, `exp`, `jti`, and any explicitly required token-purpose/client claim.
- The API validates signature, exact issuer, exact audience, algorithm, key ID, type, expiry, not-before, subject and active account/learner authorization on every protected request.
- Publish public keys at a fixed JWKS endpoint. Pin the issuer and JWKS URL in server configuration; never follow a token-supplied `jku` or arbitrary key URL.
- Keep the Ed25519 private signing key outside source control, logs, Docker image layers and ordinary committed configuration. Define key rotation and overlap before issuing real beta accounts.
- `jti` is an identifier, not replay protection by itself. Access tokens remain bearer credentials; TLS, short lifetime and revocation strategy matter.

### Closed-beta login proposal

- One-time, high-entropy invitation code with expiry and server-side hashed storage; consume atomically on registration.
- Passphrase/password stored with Argon2id (unique salt and current OWASP-aligned parameters); never reversible or plaintext.
- Opaque, high-entropy refresh token; store only a cryptographic hash; rotate on every refresh; detect reuse of an already rotated token and revoke that token family.
- Rate-limit login, invitation redemption and refresh; use generic authentication errors; audit registration, failed login, refresh reuse and revocation.
- No public self-registration. No password reset or account recovery should be improvised; define an owner-controlled recovery path before enabling accounts.
- For the first beta, recommend one principal maps to one learner, with explicit invitations and revocation. This cardinality remains Lucas's decision; do not silently encode it into domain records.

This is smaller than integrating a full external identity provider for a handful of invited testers, but it is not “free security”: credential storage, rate limits, refresh rotation, key protection, recovery and account lifecycle become application responsibilities.

## 4. Ordered implementation phases

### Phase 0 — Prototype inventory and source review (read-only)

**GPT:** Review the exact untracked files, package manifest, migrations/schema, route handlers, auth module, client engine, IndexedDB adapter, backup scripts and test suite. Compare behavior to the protocol design and this plan. Produce a keep/change/reject matrix and exact approved paths.  
**Claude:** No edits. Provide complete file inventory, status, line counts/hashes, package-lock status, test commands/results, and exact source for all relevant files. Confirm no local environment, Compose, DB, publication, slot or WAL changes.  
**Lucas:** No decision beyond the single plan approval requested below.  
**Exit:** GPT has reviewed actual source, not just the summary; no unresolved critical correctness/security defect.

### Phase 1 — Canonicalize the API foundation

**GPT:** Approve the target module boundaries, route contracts, SQL migration strategy, error envelope and config schema after Phase 0.  
**Claude:** Reconcile only the approved skeleton files. Keep Fastify 5, jose and pg if dependency/API review supports them. Add typed configuration validation and fail-fast startup. Keep test-only in-memory adapters separate from production wiring.  
**Tests:** typecheck; unit tests; API startup/config failure tests; no secrets in logs; package audit review without automatic dependency upgrades.  
**Exit:** deterministic local API startup with no PowerSync dependency and no DB mutation outside the new application schema/migrations.

### Phase 2 — API-owned identity and authorization

**GPT:** Review token profile, account/learner schema, invitation consumption, passphrase hashing, refresh rotation, key lifecycle and threat model.  
**Claude:** Implement only after Lucas approves the identity/account proposal and GPT approves the exact design. No real credentials in tests or committed files.  
**Tests:** wrong issuer/audience, signature, key ID/rotation, algorithm, type, expiry/not-before, missing subject, revoked account, refresh rotation/reuse, invitation replay/expiry, login throttling and cross-learner access.  
**Exit:** no protected route can execute before authentication and authorization pass; test keys/accounts are synthetic.

### Phase 3 — Server sync correctness

**GPT:** Review SQL constraints, transaction ordering, sequence allocation, idempotency race handling, tombstones and pull snapshot semantics.  
**Claude:** Implement migrations and push/pull routes, one mutation transaction per record, durable receipts and ordered change events. Ensure retryable failures do not masquerade as committed acknowledgements. Ensure a mutation ID reused with a different canonical payload is rejected.  
**Tests:** duplicate concurrent mutation delivery; response loss after commit; crash/rollback before commit; same ID/different payload; per-learner sequence commit order under concurrency; independent batch outcomes; cross-learner isolation; tombstone replay; cursor tampering/scope mismatch/key rotation; bootstrap snapshot concurrent with writes.  
**Exit:** all server invariants pass against disposable PostgreSQL and no existing `llp_app` tables/publication/slot/WAL settings are modified.

### Phase 4 — Client persistence and offline behavior

**GPT:** Review client transaction boundaries, outbox state machine, schema migration and multi-tab locking.  
**Claude:** Implement IndexedDB adapter as the initial candidate; keep in-memory adapter test-only. Ensure record mutation + outbox enqueue is one local transaction; applying a pull page + advancing cursor is one local transaction; keep pending conflicts/rejections recoverable.  
**Tests:** browser restart, offline creation/update, duplicate retry, page-apply failure, quota/storage error, tab concurrency, schema upgrade, stale client, local database loss and resnapshot.  
**Exit:** supported browser/device matrix explicitly recorded; no durable-offline claim for untested combinations.

### Phase 5 — Backup and restore

**GPT:** Review encryption, key handling, retention, consistency checks, restore procedure and data-loss boundaries.  
**Claude:** Adapt the prototype scripts only after the destination and secret-handling design are approved. Use encrypted backups off the Mac; restore to an isolated scratch database; verify schema, rows, receipts, feed sequence, tombstones and relationships.  
**Lucas:** Select backup destination, key custody, retention and restore operator.  
**Exit:** automated backup verification and successful documented restore drill. A damaged/truncated backup and wrong key must fail safely.

### Phase 6 — Mac deployment and browser reachability

**GPT:** Review exact run configuration, TLS/Tailscale topology, resource limits and operational runbook.  
**Claude:** First run a read-only resource baseline, then a separately approved comparison of (A) native Node + existing PostgreSQL container and (B) Node + PostgreSQL in Docker. Measure idle/peak memory, CPU, startup/restart, disk and a small concurrent synthetic load. Do not stop/remove PowerSync or alter the existing database during the comparison.  
**Lucas:** Approve Tailscale invitations/certificate setup and any install/configuration, backup destination or container changes as separate exact tasks.  
**Tests:** HTTPS secure-context check on supported browsers; service-worker registration; OPFS/IndexedDB behavior as applicable; offline startup; host sleep/restart; tailnet-only reachability; verify no public exposure/Funnel/port-forward.  
**Exit:** repeatable start/stop/restart instructions, memory headroom and documented recovery behavior.

### Phase 7 — Closed synthetic beta acceptance

**GPT:** Review the complete evidence and issue a go/no-go recommendation.  
**Claude:** Run only the approved acceptance suite and produce a report with exact commands, versions, exit codes, logs and side effects.  
**Lucas:** Approve tester invitations and start of the closed beta.  
**Exit:** all security, sync, browser, backup/restore and operational acceptance criteria pass; OQ-014 remains a hard block on real personal data.

## 5. Prototype review rules

The reported 48 passing tests and restore drill are useful evidence, not yet independently verified by GPT. The skeleton remains an untracked prototype until its actual files and test logs are reviewed.

Initial disposition based on the summary:
- **Likely keep:** Fastify 5 + jose + pg; strict JWT verification; per-mutation transactions; mutation receipts with payload hash; per-learner row-lock sequence; append-only evidence; tombstones; HMAC scope-bound cursor; durable client outbox; atomic page+cursor apply; explicit conflict/rejection retention; encrypted dump/restore verification.
- **Require careful review/change:** first-party token issuer and refresh lifecycle; invitation/passphrase authentication; transaction-level idempotency race handling; snapshot high-water semantics; cursor key rotation; IndexedDB multi-tab and transaction lifetime; backup key handling and off-device transfer; restore script safety and scratch DB isolation.
- **Do not treat as production:** in-memory client store; in-process static JWKS without key lifecycle; tests run only in a disposable container; any claim of browser durability, Mac/ARM64 compatibility, load capacity or multi-tab correctness.
- **Do not retain blindly:** unreviewed dependencies, broad permissions, automatic schema changes against the existing `llp_app`, environment defaults that bind publicly, destructive cleanup, or scripts that can target the real database by mistake.

## 6. Dangerous boundaries and explicit approvals

Separate Lucas approval is required before:
- installing or upgrading packages/runtimes, Docker images or Mac services;
- changing Compose, starting/stopping/removing existing containers, volumes or networks;
- any SQL against the existing `llp_app`, especially publication/slot/WAL changes;
- creating credentials, signing keys, invitation codes or real accounts;
- configuring Tailscale, HTTPS certificates, DNS, firewall, router or public reachability;
- selecting backup provider, transferring data, storing keys or running restore against a non-scratch database;
- using any real personal learner data;
- deploying, purchasing hosting, triggering CI/GitHub Actions or changing branches.

Claude must stop on an unexpected target, destructive prompt, secret exposure, data migration, public bind, or any command outside the exact approved task. Preserve the current untracked prototype and all other local state.

## 7. Approval request

Lucas is asked to approve this bounded implementation plan and the recommended application-owned identity approach (API-issued EdDSA access JWTs; one-time invitations; passphrase authentication; hashed rotating refresh tokens; one principal per learner for the first beta). Approval permits Phase 0 read-only source inventory/review only. It does not authorize implementation, installs, database changes, Tailscale setup, backup configuration or deployment. Those phases require their stated gates and separate approvals.
