# Application-owned Sync Protocol — Mac Private Beta Design

**Date:** 26/12/2026  
**Status:** Design proposal under Lucas-approved architecture selection; protocol details and implementation remain gated.  
**Decision authority:** LLP-DEC-018  
**Scope:** Small private beta hosted on Lucas's MacBook M1, using Node.js 26 + TypeScript + Fastify and PostgreSQL 18.x. Cloudflare Workers/D1 is a later alternative, not the beta target.

## 1. Purpose and constraints

This design applies the V0-008 identity/device/record model and the approved V0-003A–D domain contracts to application-owned synchronization. It preserves LLP-DEC-003's local-first direction and LLP-DEC-012's domain/application boundaries.

The server is authoritative for authentication, authorization, accepted record versions, mutation receipts and the ordered change feed. A client remains usable offline within the supported local-storage boundary. Synchronization transports domain records and events; it does not redefine learning semantics.

Non-negotiable constraints:

- The API validates the original access token, including exact issuer and audience, before any protected read or write.
- A client never chooses the authenticated learner/principal by supplying an arbitrary user ID.
- Each upload is independently idempotent and receives a durable, queryable acknowledgement only after its transaction commits.
- Download progress is checkpointed only after the client has durably applied the complete page.
- Evidence is append-only. Corrections and invalidations are new, linked records; synchronization never silently rewrites evidence.
- No generic last-write-wins policy for learning evidence, progress, content or learner-model state.
- No personal learner data is allowed until OQ-014 is resolved and separately approved. Synthetic/non-personal data only is the recommended beta default, but Lucas has not yet confirmed that default.
- This is a protocol design, not authorization to implement, install, configure, deploy or change a database.

## 2. Identity and authorization model

### 2.1 Stable identifiers

Use opaque UUIDs (UUIDv4 or UUIDv7, selected consistently) for:

- `principal_id`: derived from the validated token's `sub`; it identifies the authenticated account principal, not a client-selected learner.
- `learner_id`: stable V0 learner identity. The server maintains the principal-to-learner membership/ownership mapping.
- `device_id`: generated once per app installation and stored durably with that installation's local database. Reinstalling creates a new device identity; it does not create a new learner.
- `record_id`: stable identity of a syncable domain record, generated client-side before the first upload so offline creation and retries retain the same ID.
- `mutation_id`: stable UUID for one logical upload operation, persisted in the local outbox until a terminal server acknowledgement is durably applied.

IDs are identifiers, not credentials. The API must authorize each record against the learner/account scope on every request. A request body may include `learner_id` or `device_id` for consistency checks and audit context, but those values never establish authorization.

### 2.2 Account mapping

After token validation, resolve `sub` to an internal principal and then to the permitted learner/account scope. For the initial private beta, the account cardinality and invitation policy remain an owner decision; do not assume that one principal always equals one learner or that shared accounts are allowed.

Reject unknown, disabled, unlinked or unauthorized principals. Do not create an account or learner implicitly as a side effect of a sync request. Membership changes and account recovery require separate authenticated application flows and audit records.

## 2.3 Mapping to V0-008 logical record families

The learner-data push/pull feed is limited to the V0-008 learner-owned source families:

| V0-008 logical family | Own-sync treatment |
|---|---|
| Attempt | Client-created stable source record; upload idempotently; preserve referenced content/assessment versions and device origin. |
| Response observation | Separate immutable source observation; upload independently with stable record and mutation IDs. |
| Evidence interpretation/scoring | Versioned, provenance-bearing record linked to its observation/attempt; append a new interpretation when corrected. |
| Correction/invalidation/supersession | Append-only linked record; never update the original observation to erase history. |
| Review-state mutation | Upload review events/mutations with policy/version context; derive current scheduling state from canonical events and approved rules. |
| Learner/account binding | Server-owned mapping from authenticated principal to learner; never created implicitly by a sync upload. |
| Immutable content versions/releases | Separate server-to-client distribution flow; clients do not upload or mutate canonical releases. |
| Estimates, aggregates and schedule projections | Derived state; not treated as source evidence or accepted as an arbitrary client overwrite. |
| Sync metadata | Mutation receipts, feed events, cursors and tombstones; infrastructure metadata, not learner proficiency data. |

The sync API therefore does not collapse an attempt, response observation, score, correction and derived estimate into one mutable “progress” row. Content release distribution is deliberately separate from learner-source upload/download. This follows V0-008 §§3–5 and the V0-003A–D contracts.

## 3. Authentication: strict JWT validation in Fastify API

The API is the sole public application security boundary. Use a maintained JOSE implementation and a configured trust profile. For every protected endpoint:

1. Parse a bearer access token; reject absent, malformed or ambiguous authorization.
2. Verify the cryptographic signature using keys fetched from the configured, trusted JWKS URL. The JWKS URL is configuration, never taken from an untrusted token header or arbitrary `jku`.
3. Enforce an explicit algorithm allow-list; reject `none`, algorithm/key-type mismatches and unsupported algorithms.
4. Require exact configured `iss` equality and exact configured `aud` membership/equality according to the issuer's documented token contract. Do not use substring, suffix or permissive wildcard matching.
5. Validate `exp`; validate `nbf` when present/required; apply only a small, explicit clock-skew allowance. Require a non-empty `sub`.
6. Validate required token type/use and any required client/application claim to prevent accepting an ID token or token minted for another purpose as an API access token.
7. Resolve the verified `sub` to an active principal and enforce authorization for the requested learner scope.

JWKS handling: cache keys for a bounded period; on an unknown `kid`, refresh the configured JWKS once and retry verification. If refresh fails or the key remains unknown, fail closed. Never fall back to stale unknown keys, decode-only validation or an alternate issuer. Key rotation and issuer outage behavior must be tested.

Configuration values still required from Lucas: exact issuer URL, audience value(s), JWKS URL (or issuer metadata URL from which the trusted JWKS URL is pinned), accepted signing algorithms/token profile, and the identity provider/account approach. These are not yet supplied and must not be guessed.

### 3.1 Mandatory negative authentication tests

Reject and prove rejection for: wrong issuer; wrong audience; invalid signature; expired token; not-yet-valid token; unsupported or `none` algorithm; unknown key after refresh; missing/empty `sub`; wrong token type/purpose; malformed bearer token; disabled principal; and valid token attempting another learner's records. Verify that no protected query or mutation occurs before authentication and authorization succeed.

Tailscale, if selected, is only a network-access layer. It does not replace JWT verification or record-level authorization.

## 4. Upload protocol: per-record idempotent mutations

### 4.1 Client outbox

Each local domain change that needs synchronization creates an immutable outbox item in the same local transaction as the corresponding local record change. The item contains:

- `mutation_id`, `record_id`, `entity_type`, `operation` (create/update/delete/correction as applicable), and `schema_version`;
- the expected `base_version` for mutable records (null for create);
- the complete mutation payload or a deterministic patch with a defined canonicalization/versioning rule;
- the local `device_id` and client-observed timestamp for diagnostics only.

The client must persist the outbox item before showing the mutation as safely queued. Network delivery is at-least-once: retry the same `mutation_id` and identical canonical payload until a durable acknowledgement or explicit terminal rejection is stored locally. Never generate a new mutation ID just because a request timed out.

### 4.2 API shape

Proposed endpoint: `POST /v1/sync/push`.

Accept a bounded batch of independent mutation envelopes. Process each envelope with its own transaction/result so one conflict or invalid record does not silently discard unrelated valid items. The API returns one result per `mutation_id`:

- `accepted`: server committed the domain change and change-feed event; includes server record version and durable receipt.
- `duplicate`: this exact mutation was already committed; return the original receipt and outcome.
- `conflict`: base version is stale; return current server version/state or a safe reference for fetching it.
- `rejected`: permanent validation/authorization/schema failure with a stable machine-readable reason.
- `retryable`: no durable outcome was committed; client may retry the same ID and payload.

A batch HTTP success is not itself an acknowledgement for every item. The client removes an outbox item only after it has durably stored that item's terminal result. A conflict is not a successful application of the proposed change; preserve the local draft for explicit resolution.

### 4.3 Server transaction and receipt

Use PostgreSQL uniqueness constraints for `(principal_id, mutation_id)` and a payload hash. Within one database transaction:

1. Check for an existing receipt. If found with the same canonical payload hash, return the original result. If the same mutation ID is reused with a different hash, reject it as an idempotency-key misuse/security event.
2. Lock/check the target learner scope and current record version.
3. Validate schema version, domain invariants, ownership and allowed operation.
4. Apply the domain mutation (or append an evidence/correction record).
5. Allocate the next ordered change-feed sequence for that learner/scope.
6. Append the change-feed event and persist the terminal mutation receipt in the same transaction.
7. Commit, then return the receipt.

A timeout after commit is safe: the retry finds and returns the original receipt. A crash before commit leaves neither the domain mutation nor its feed event/receipt committed. Do not acknowledge an upload before commit.

### 4.4 Per-record upload ordering

The client may upload independent records concurrently, but mutations for the same record must preserve causal order. Prefer one in-flight mutation per record until acknowledged; later mutations can be coalesced only when doing so preserves domain meaning and evidence history. If a later mutation depends on an unacknowledged create/update, retain that dependency and submit it after the earlier acknowledgement.

## 5. Download protocol: ordered changes and durable checkpoints

Proposed endpoint: `GET /v1/sync/pull?cursor=<opaque>&limit=<bounded>`.

- The cursor is opaque, versioned and bound server-side or cryptographically to the authorized learner scope and protocol version. It must not expose or allow a client to choose another learner's sequence.
- The response contains ordered change events, tombstones, a `next_cursor`, and a `has_more` indicator. Every event includes stable event ID, record ID, entity type, operation, server sequence, record version, schema version and payload (or a deliberate fetch reference).
- Initial bootstrap returns a consistent snapshot at a server-issued high-water mark, followed by change events strictly after that mark. This prevents a write committed during snapshot creation from falling between the snapshot and incremental feed.
- Incremental pages are ordered by a per-learner monotonic sequence. Do not rely on timestamps or an ordinary PostgreSQL sequence alone for commit order: transactions can allocate sequence values and commit out of order.
- Recommended small-beta allocation: lock a per-learner sync-state row, increment its sequence inside the same transaction as the domain write and feed event, and commit atomically. This serializes sequence allocation per learner, which is a reasonable correctness-first trade-off for a handful of testers. Revisit only if measured contention warrants a more complex design.
- The server returns the last fully included sequence as the page checkpoint. It may return the same page again; replay must be harmless.

The client applies each page and persists the resulting cursor in one local database transaction. If applying any event fails, neither the page's cursor nor a partial page application is committed. The client requests the same page again and uses event IDs/versions to make replay idempotent. Advance the cursor only after the full page is durable.

### 5.1 Deletes and tombstones

A delete is a change-feed tombstone, not an invisible hard delete. Retain tombstones until a documented retention/compaction policy can prove that supported clients have passed the deletion checkpoint or have been forced through a full resnapshot. For the private beta, prefer retaining tombstones and avoiding compaction rather than optimizing storage prematurely.

## 5.2 Shared content and derived-state distribution

V0-008 separates learner-owned bidirectional source records from governed immutable content and derived state. The pull/push endpoints in this design are for authorized learner records and their synchronization metadata; they are not a generic bidirectional table replication mechanism.

- **Content releases:** publish immutable content objects, assessment/rubric versions and release manifests through a distinct server-to-client download path (for example, a versioned manifest plus immutable asset URLs). Clients verify version, compatibility and release status before activation. Client sync requests never create or modify canonical content.
- **Historical references:** attempts and observations retain the exact content, assessment and rubric version identifiers used at the time. A newer release must not rewrite historical references.
- **Derived estimates and projections:** compute from eligible source evidence under named policy versions, or distribute them as explicitly versioned caches. They are not accepted as independent source facts from a client.
- **Operational metadata:** cursors, receipts, tombstones and retry state stay separate from learner-domain evidence and are excluded from proficiency calculations.

The precise content delivery/cache policy, release authorization and whether derived projections are recomputed on-device or server-side remain separate design decisions. This sync protocol does not silently resolve them.

## 6. Conflict and convergence rules

There is no single conflict rule for all record types.

- **Append-only evidence/observations:** each observation has a stable record ID and is immutable. A second device creates a separate observation; duplicate delivery of the same mutation is deduplicated by mutation ID. Corrections, invalidations and retractions are new linked records with actor, reason and timestamp. Never overwrite evidence.
- **Versioned mutable records:** require `base_version`. If it matches, accept and increment the server version. If it does not, return `conflict` with current canonical state/version. The client preserves its attempted change and offers a deliberate merge or user choice.
- **Content and curriculum:** server-authored, versioned and provenance-bearing. Clients download approved versions; clients do not upload edits unless a separately authorized authoring role exists.
- **Learner-model estimates:** treat observations as source evidence and estimates as derived state. Prefer recomputation from canonical evidence and versioned derivation rules; do not allow devices to overwrite a newer server estimate with a stale local estimate.
- **Review scheduling:** store the underlying review/answer events and relevant algorithm/version inputs. Device-local scheduling may be provisional offline; reconcile from canonical events and approved scheduling rules. A device timestamp is diagnostic, not a global ordering authority.
- **Tombstones:** deletes are versioned events and participate in the same ordered feed.

The server's accepted state plus its ordered feed is the convergence authority. Do not use generic last-write-wins, wall-clock timestamp comparison or silent field-level merging for learning data.

## 7. Schema evolution and protocol compatibility

Every mutation and event carries an explicit schema/protocol version. The API maintains a compatibility policy for the currently supported client versions. Unknown future versions are rejected safely; known older versions are upgraded through explicit, tested transformations before domain validation. If a client is too old to continue safely, return a structured `upgrade_required` response and preserve its local outbox for export/recovery rather than discarding it.

Database migrations are forward, reviewed and tested against representative persisted data. Never make a migration that silently drops pending outbox items, evidence or checkpoints. Include a rollback/restore plan for every migration that changes stored data.

## 8. Recovery, backup and data integrity

- PostgreSQL is the server source of truth. Use regular logical/physical backup strategy appropriate to the eventual deployment; for the small beta, a consistent database backup plus documented restore is the minimum.
- Keep backups off the Mac, encrypted in transit and at rest, with access restricted. Daily off-device backup is proposed but remains Lucas's unconfirmed default.
- Test restoring to an isolated database and verify record counts, mutation receipts, feed sequence continuity, tombstones and representative evidence relationships. A backup that has never been restored is not proven recovery.
- On client local-store loss, recover by authenticated full snapshot and then incremental pull. Pending unsent local mutations cannot be recovered from the server; offer an explicit export/recovery path where feasible and explain that clearing browser storage can lose unuploaded work.
- On server restore, restore the database and its mutation receipts/change feed consistently from the same recovery point. Do not restore domain tables without corresponding receipts/feed events.
- If a cursor is invalid, expired or incompatible, return a structured `resnapshot_required`; client takes a new consistent snapshot and does not silently jump its cursor.
- Monitor database disk, connection count, backup age and restore success. PostgreSQL WAL settings/replication slots are not needed for this own-sync design unless a separate logical replication consumer is later introduced.

## 9. Migration and portability

Keep the contract independent of Fastify, PostgreSQL-specific types and the Mac host:

- Versioned HTTP/JSON endpoints and stable payload schemas.
- Repository/service interfaces around persistence and transactions.
- PostgreSQL implementation uses ordinary transactions, unique constraints and a per-learner feed sequence row; avoid embedding SQL behavior in domain logic.
- Export learner-scoped data, mutation receipts, feed events, tombstones and schema versions in a documented format.
- VPS migration: provision a compatible Node.js runtime and PostgreSQL, restore/export-import the database, configure the same issuer/audience/JWKS trust profile and TLS, then move the API endpoint. Clients retain local data/outbox and either continue with compatible cursors or perform a deliberate resnapshot.
- Cloudflare later: retain the same HTTP contract and domain validation, implement a D1 repository/transaction adapter, translate PostgreSQL schema/SQL to SQLite/D1, and validate transaction/sequence semantics under Worker limits. This is an adapter and data migration project, not a zero-effort host switch.

A migration rehearsal with synthetic data is required before any move involving learner data.

## 10. Acceptance tests required before implementation can be considered complete

1. All JWT negative cases in §3.1 and cross-learner isolation.
2. Repeated identical mutation after timeout returns the same receipt and applies once.
3. Same mutation ID with different payload is rejected.
4. Server crash before commit leaves no partial state; response loss after commit is safely retried.
5. Each batch item has an independent result; one conflict does not lose unrelated accepted mutations.
6. Concurrent writes for one learner produce a gap-free committed feed order; no page skips a late-committing lower sequence.
7. Client crash during page apply leaves cursor and page state unchanged; replay applies exactly once.
8. Tombstones reach offline clients and survive until the retention rule allows compaction.
9. Stale mutable writes produce visible conflicts; evidence remains append-only across devices.
10. Schema upgrade, too-old client, invalid cursor and resnapshot flows preserve local outbox and evidence.
11. Backup restore reproduces domain state, receipts and feed consistently.
12. Mac host unavailable: clients continue offline and retry without data loss when it returns.
13. Browser storage failure/eviction is surfaced; no in-memory fallback is claimed as durable.

## 11. Remaining owner decisions

This design deliberately leaves the following owner choices open: exact identity provider and JWT trust values; principal/learner/account cardinality and invitations; Tailscale-only access; acceptable Mac downtime; daily encrypted off-device backup destination/ownership; synthetic-only beta boundary and OQ-014 privacy gate; supported browser/device matrix and local durable-store/outbox behavior; conflict UX for mutable records; retention/export/deletion policy; and the point at which a paid Brazil-region host replaces the Mac.

See LLP-DEC-018 for the concise decision register and recommendations. No implementation or local Docker change is authorized by this design.
