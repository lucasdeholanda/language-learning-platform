# V0-008 — Logical Persistence and Synchronization Model

**Status:** Design proposal; not approved for implementation. Synchronization technology assumptions amended by LLP-DEC-018 for the private beta.  
**Work item:** V0-008 — Implement source evidence persistence and portability  
**Design artifact:** Logical persistence and synchronization model  
**Branch:** `design/v0-plan-revision-2`  
**Date:** 25/12/2026  
**Authority:** Architecture proposal by ChatGPT; Lucas retains owner approval for product, privacy, identity, operational and UX decisions. Claude executes only separately approved exact handoffs.

**Decision update (26/12/2026):** LLP-DEC-018 selects Mac-hosted application-owned Node/Fastify sync + PostgreSQL for the private beta. The PowerSync-specific selection and evaluation gate in the original version of this model are superseded for that beta. LLP-DEC-003, LLP-DEC-010 and LLP-DEC-012 remain in force. The protocol design is [application-owned-sync-protocol-design](application-owned-sync-protocol-design-2026-12-26.md).

## 1. Executive summary

This document translates the approved V0 domain contracts into a technology-neutral logical model for durable local persistence, backend synchronization and portability. It identifies record families, source-of-truth boundaries, ownership, offline behavior and the contracts still needed before implementation.

It deliberately does **not** define PostgreSQL tables, SQL migrations, PowerSync streams/publication membership, API payloads, a JWT configuration, conflict algorithms, export file formats or application code. Those are downstream designs and remain gated.

The existing local database inventory found only `public.llp_test_records`, a synthetic evaluation fixture. It is not a product entity and must not be used as the basis for a product schema or sync allowlist. The broad `powersync` publication is evaluation scaffolding, not a product data contract.

## 2. Canonical inputs and binding constraints

This proposal is subordinate to:

- LLP-DEC-001 — conceptual learner model.
- LLP-DEC-003 — local-first with backend synchronization.
- LLP-DEC-011 — original technology foundation, amended for the private beta by LLP-DEC-018; its PowerSync selection/gate is historical for this beta.
- LLP-DEC-018 — Mac-hosted application-owned sync API + PostgreSQL selection for the private beta.
- LLP-DEC-012 — approved V0-003A–D domain/evidence/content contracts and V0-002B architecture boundaries.
- LLP-DEC-014 — approved evidence-quality/applicability and related architecture follow-ups.
- V0-004 — evidence quality, independence and correction contract.
- V0-011A — assessment applicability contract.
- V0-003A — stable learner/device/source-record identity semantics.
- V0-003B — attempts, response/evidence observations, provenance and append-only correction semantics.
- V0-003C — estimates as derived state, traceable to evidence and policy.
- V0-003D — immutable content versions/releases and historical interpretation.
- `docs/architecture/offline-first-requirements.md`.
- `docs/decisions/architecture-contracts-and-boundaries.md` and `docs/decisions/open-questions.md`.

Binding constraints:

1. Core study, downloaded lesson use, review and evidence capture must work offline within the supported platform boundary.
2. Source learner records must survive restart and synchronize later; synchronization must not silently lose, overwrite, duplicate or reinterpret evidence.
3. Stable learner, device-installation and syncable-record identities are distinct.
4. Attempts and evidence observations are source records. Corrections/invalidation are linked, auditable records; accepted source observations are not updated in place to erase history.
5. Estimates and summaries are derived/rebuildable, not source evidence.
6. Content is versioned and released as immutable versions/manifests. Historical attempts retain exact versions.
7. Backend authorization, learner binding, validation, idempotency and domain conflict policy are application responsibilities. Replication is not authorization.
8. No personal learner data may be synchronized until OQ-014 is resolved and approved.
9. For the private beta, the application-owned API is responsible for strict issuer/audience validation and application authorization as specified by LLP-DEC-018. The old PowerSync acceptance gate no longer applies to this beta.
10. No database schema or synchronization implementation is authorized by this design.

## 3. Logical persistence domains

The following are logical record families, not proposed SQL tables. A single family may later map to multiple physical records or a versioned envelope; several families must not be collapsed if doing so would destroy their distinct lifecycle or authority.

### 3.1 Learner-owned source records

| Record family | Logical contents | Durability / offline behavior | Synchronization intent |
|---|---|---|---|
| Attempt | Stable attempt identity; learner/device origin; activity, content-release and assessment versions; language context; lifecycle status; performance-time and receipt-time provenance | Durable local source record; create and complete/interupt offline | Required across devices, subject to identity, privacy and sync gates |
| Response observation | One independently meaningful response/performance observation; attempt reference; ordinal/subtask; exact prompt and rubric versions; response representation or explicit omission; conditions and timestamps | Durable locally with its attempt; no silent discard on quota/restart | Required when retained as learner source evidence; retention rules are owner-gated |
| Evidence interpretation / scoring record | Scoring/evaluation result, evaluator/method provenance, quality/applicability references and interpretation version | Preserve the original interpretation and later revisions as traceable history | Required if it is part of the accepted evidence record; exact split from observation remains a contract detail |
| Correction / invalidation / supersession record | Link to original observation/interpretation; reason; new interpretation or invalidation status; actor/policy provenance | Append-only correction history; never destructive replacement | Required; retries preserve stable identity and correction links |
| Learner-authored source data | Explicit learner-created data only where a later approved feature requires it | Durable locally; privacy classification before collection | Undecided per feature; do not invent a generic learner-profile sync payload |
| Review-state mutation | Scheduling target, due-state change, review event and policy/version context as needed | Review workflow remains usable offline | Cross-device synchronization is required for coherent multi-device state, but exact event/state semantics and conflict policy remain open |
| Learner/account binding | Server-side mapping from authenticated principal to stable learner identity | Not created by anonymous local installation alone | Server-authoritative; blocked on OQ-014/OQ-016 and an approved identity lifecycle |

Attempt, observation and correction records are source facts or auditable interpretations. They are not interchangeable with a task completion flag, XP, streak, aggregate score or current estimate.

### 3.2 Shared governed content

| Record family | Logical contents | Local behavior | Synchronization / distribution intent |
|---|---|---|---|
| Content object and immutable version | Logical content identity, immutable version identity, language configuration, provenance, schema version and dependencies | Download and retain exact versions needed by active/offline work | Published content flows from governed release source to clients; not learner-owned bidirectional data |
| Assessment / rubric versions | Versioned task target, conditions, scoring method and accepted response semantics | Keep exact referenced versions available for offline attempt interpretation | Distributed as immutable release content |
| Content release manifest | Exact compatible set of content versions, validation gates, rights and compatibility metadata | Download, validate and activate atomically or with an explicitly safe partial-download policy | Server-to-client distribution; clients do not mutate canonical releases |
| Validation / approval records | Review of exact version/release under schema, linguistic, pedagogical, assessment-validity and rights gates | Available for audit and release validation | Governed, read-mostly distribution; release authority remains an owner/process gate |

A content update must not mutate an already downloaded version or rewrite historical attempt references. Content synchronization and learner-record synchronization are separate logical flows with different ownership and conflict behavior.

### 3.3 Derived and disposable state

| Record family | Authority | Rebuild / loss rule | Cross-device treatment |
|---|---|---|---|
| Proficiency estimates and aggregates | Derived from eligible evidence under a named policy | Rebuild from source evidence and versioned policy; never reconstruct source evidence from estimates | May be recomputed on device/server or distributed as a cache only after consistency policy is chosen |
| Due-date projections and schedule summaries | Derived from approved review policy and review-state inputs | Rebuildable; time passage alone is not evidence of forgetting | Recompute or synchronize according to the still-open scheduling contract |
| Search indexes, UI state, temporary queues and content caches | Local implementation/cache state | Disposable only where rebuilding is safe; pending source writes are not disposable | Device-local unless a separate feature requires otherwise |
| Sync transport metadata | Infrastructure state for cursors, acknowledgements, retries and diagnostics | Must support recovery and idempotency; not a replacement for domain source records | Per-device/server protocol state; retention and recovery semantics remain to be designed |

A local outbox or equivalent durable pending-write mechanism is a **design requirement to evaluate**, not a selected implementation. Pending source records must survive restart and transient network failure. Queue cleanup may occur only after a defined, durable acknowledgement/recovery rule.

## 4. Logical ownership and authority

| Concern | Logical owner / authority | Boundary |
|---|---|---|
| Domain meaning and invariants | Learning domain | Independent of UI, browser, database, API framework and sync provider |
| Local durable source persistence | Local persistence adapter | Stores validated domain records; must not redefine domain meaning |
| Authenticated learner binding and access control | Backend application/identity boundary | Must validate principal-to-learner binding on every relevant operation; replication filters alone are not authorization |
| Canonical learner source history | Backend after accepted synchronization, with local source records retained until safely acknowledged | Exact authority and recovery semantics require OQ-013 design; backend acceptance cannot silently rewrite local evidence |
| Content authoring, approval and release | Governed content workflow | A client may consume immutable releases, not publish canonical content |
| Derived estimates | Domain derivation policy | Reproducible from eligible source evidence and exact policy version |
| Sync transport | Adapter/provider | Moves records; does not decide validity, ownership, evidence eligibility or domain conflict resolution |

The phrase “backend canonical” must not be interpreted as permission for last-write-wins on source evidence. A server can reject or quarantine an invalid/conflicting transfer, but it must preserve enough source identity and diagnostics for safe recovery.

## 5. Offline lifecycle and synchronization boundary

### 5.1 Local write lifecycle — logical proposal

1. A user action creates a source record with stable identity and origin context while offline or online.
2. The application validates domain invariants locally to the extent possible and persists the source record durably before reporting successful completion.
3. The record becomes pending synchronization without changing its logical identity.
4. When connectivity is available, the client submits the record and its stable idempotency identity through an authenticated application boundary.
5. The backend authenticates the principal, resolves the permitted learner identity, validates schema/domain/provenance and applies the approved duplicate/conflict rules.
6. The backend returns an explicit accepted, already-accepted, rejected or needs-reconciliation outcome with a recoverable reference. Exact response contract is open.
7. The client records acknowledgement/rejection state durably. Rejected source data remains available for correction/export/retry according to an approved recovery policy; it is not silently deleted.
8. Downloads deliver authorized learner state and immutable content releases. Client application of a batch must be safe under interruption and retry.

This is a logical sequence, not a final wire protocol. Authentication, request envelopes, acknowledgement semantics, ordering, pagination, cursor management, batch atomicity and retry/backoff remain unresolved.

### 5.2 Required separation of flows

- **Learner source upload:** attempts, observations, corrections and approved review-state mutations; client-originated, authenticated, idempotent and validated.
- **Learner state download:** records the authenticated learner is authorized to access; server-authorized and safe to resume.
- **Content release download:** immutable published content; version/compatibility/rights validation, independent of learner evidence writes.
- **Derived-state refresh:** estimates and projections; rebuildable, policy-versioned and not authoritative over source evidence.
- **Operational sync metadata:** acknowledgements, cursors and retry state; infrastructure-only, minimized and never used as learner proficiency data.

For the selected private beta, application-owned API endpoints transport learner-source uploads and authorized learner-state downloads. Shared immutable content releases remain a separate server-to-client distribution flow. Cloudflare Workers/D1 may be evaluated later; PowerSync is not part of the beta path.

## 6. Identity and ownership model

The conceptual identity distinctions are fixed by V0-003A; concrete identifiers and lifecycle remain open:

- **Learner identity:** stable person-level domain identity, not email, login credential, device ID or identity-provider subject.
- **Device-installation identity:** one browser installation/profile; distinct from learner and may be reset/revoked under an as-yet-undefined lifecycle.
- **Source-record identity:** stable unique identity for each attempt, observation, correction and independently synchronized mutation; reused across retries/import/export.
- **Content identity/version:** stable logical content ID plus immutable version ID; not owned by the learner.
- **Authenticated principal:** external identity-provider subject mapped by backend to an authorized learner; not the learner ID itself.

Anonymous/local-first use, account creation, account linking, shared devices, multiple learners per browser, device reset, revocation, account deletion and account recovery are not decided. No identity provider or token issuer is selected by this model.

## 7. Conflict, idempotency and recovery requirements

The following are requirements; algorithms are not selected.

| Situation | Required invariant | Unresolved design choice |
|---|---|---|
| Same source record retransmitted | Exactly one logical record; retry reuses original ID | Unique-key/idempotency ledger and acknowledgement retention |
| Same learner uses two devices | No silent loss of source evidence | Merge/reconciliation policy and per-record ownership |
| Concurrent corrections | Preserve both history and provenance; no destructive winner | Conflict classification, adjudication and supersession rules |
| Conflicting review-state updates | Preserve a coherent review history and deterministic current state | Event-log versus versioned-state strategy; scheduler policy |
| Content version changes while offline | Historical attempt remains tied to old exact version | Retention window and compatibility/withdrawal behavior |
| Interrupted upload/download | Safe resume/retry without duplication or partial corruption | Batch boundaries, cursor/checkpoint and atomic-apply semantics |
| Device lost/reset | Do not claim recovery unless acknowledged server data and backup semantics support it | Device recovery, unacknowledged-write exposure and user-facing disclosure |
| Schema/contract evolution | Old source records remain interpretable or are migrated by explicit versioned rules | Version negotiation, forward/backward compatibility and migration policy |
| Account deletion/erasure | Follow approved privacy/legal policy without silently corrupting remaining audit/provenance requirements | Deletion, anonymization, tombstones, retention and legal exceptions |

**Prohibited default:** generic last-write-wins for attempts, response observations, evidence interpretations or correction history. A timestamp is not a safe conflict-resolution policy.

## 8. Portability, backup and recovery

Export/import is a separate portability and recovery capability, not a substitute for multi-device synchronization.

A future export contract should at minimum preserve:
- stable source-record identities and record relationships;
- learner/device origin metadata only to the extent approved by privacy policy;
- exact activity/content/assessment/rubric/release versions or resolvable version references;
- observation, scoring, assistance, quality, correction and invalidation provenance;
- schema/contract version and export creation metadata;
- clear distinction between source records, derived snapshots, caches and transport metadata.

A future import must validate the complete package and compatibility before applying it, preserve original IDs, be idempotent, avoid partial application on invalid packages, and report conflicts/rejections without silently discarding records.

Still open: export encryption/password model, portability format, whether export includes raw responses/media, backup cadence/location, restore semantics, key loss, retention and deletion. These depend on OQ-014 and Lucas's privacy/product decisions. No backup provider or storage location is selected.

## 9. Candidate logical-to-physical mapping — deliberately not selected

The logical families above may later be represented by:
- normalized relational records with explicit foreign keys and immutable version references;
- an append-oriented source-record model plus separate mutable projections;
- provider-specific sync metadata and server-side authorization structures.

The preferred direction for source evidence is **append-oriented records plus explicit derived projections**, because it best preserves the approved history and correction semantics. This is a logical design preference, not approval of event sourcing as a full architecture. A conventional relational model with immutable source rows and linked correction rows can satisfy the same requirements and may be simpler.

Do not decide physical tables, primary-key encoding, JSON versus typed columns, ORM mapping, indexes or PostgreSQL row-level security until the detailed own-sync contracts and acceptance gates are complete. PowerSync streams/publication membership are not part of the selected private-beta design.

## 10. Unresolved decisions, alternatives and decision owners

“Lucas required” means the choice affects product promises, personal-data processing, account policy, recovery obligations, cost/operations or a previously reserved owner gate. ChatGPT may develop technical recommendations and comparisons, but must not record these as approved without Lucas.

| ID / topic | Alternatives and tradeoffs | Current recommendation | Decision authority |
|---|---|---|---|
| OQ-013A — anonymous/local learner before account | (A) require sign-in before any learner record; simplest identity/sync but weak offline onboarding. (B) create a local anonymous learner and later link it to an account; best local-first continuity but merge, duplicate-account and recovery complexity. (C) allow local-only use indefinitely with export/import; fails the approved multi-device V0 direction unless treated only as a limited pre-account state. | B as a candidate, with an explicit linking/merge protocol and no cross-device sync before authenticated binding. | **Lucas required** for account/onboarding promise; detailed identity mechanics can be proposed by ChatGPT after that choice. |
| OQ-013B — source record transport | (A) PowerSync replication; lower custom transport effort but not selected for this beta. (B) application-owned authenticated upload/download API; direct control over issuer validation, authorization and domain conflicts at higher implementation effort. (C) hybrid; more moving parts and two paths to secure. | **Selected for the private beta by LLP-DEC-018:** B, hosted on Mac with Node/Fastify + PostgreSQL. Cloudflare Workers/D1 remains a later alternative. | Architecture choice approved by Lucas; detailed protocol acceptance and implementation remain gated. |
| OQ-013C — server acceptance and local pending writes | (A) durable per-record acknowledgement; precise recovery and idempotency but more metadata. (B) batch acknowledgement; efficient but partial-batch and replay rules required. (C) cursor-based change feed; scalable but requires snapshot/cursor recovery semantics. | Per-record stable identity and durable acknowledgement as the minimum logical guarantee; batch/cursor optimization can be layered later. | ChatGPT may specify technical contract; Lucas approval required if recovery/data-loss promise or operational cost changes. |
| OQ-013D — concurrent source-record correction | (A) reject and quarantine conflict for explicit reconciliation; safest history, more support burden. (B) append competing correction records and require deterministic adjudication; preserves history but more complex. (C) automated merge only for provably commutative fields; narrower automation, formal invariants required. | A for non-commutative correction conflicts; C only for fields proven commutative. Never LWW for evidence. | ChatGPT can propose technical policy; **Lucas required** for user-facing recovery/manual-review burden. |
| OQ-013E — review scheduling cross-device | (A) synchronize review events and derive schedule on each device; reproducible but clock/policy version complexity. (B) synchronize versioned schedule state; simpler reads but concurrent updates need conflict policy. (C) server-authoritative scheduler; simpler global ordering but can weaken offline autonomy unless local provisional state is reconciled. | A is the best fit to offline operation, with explicit device-time provenance and deterministic policy versioning; final algorithm remains OQ-007. | **Lucas required** for product behavior when devices disagree; ChatGPT can specify a technical proposal. |
| OQ-013F — device loss and unacknowledged records | (A) only acknowledged server records recover; clear but some offline work can be lost with device. (B) encrypted user-controlled backup/export; stronger portability but key-loss and support burden. (C) managed encrypted backup; better recovery UX but introduces provider, cost and additional personal-data processing. | Do not promise recovery of unacknowledged records. Compare B/C before a recovery promise; retain explicit export as a separate capability. | **Lucas required**, with privacy/legal input under OQ-014. |
| OQ-014 — learner privacy and personal data | (A) minimal account-linked data, no raw response/media retention by default; lower exposure, less future re-scoring. (B) retain selected raw responses with explicit purpose/consent/retention; better audit/re-scoring, higher sensitivity and compliance burden. (C) local-only raw response with synchronized derived/approved evidence; lower server exposure, but cross-device audit/recovery limitations. | A as default; decide each raw-response/media category separately. No collection/sync before legal and owner approval. | **Lucas required + appropriate legal input.** |
| OQ-014 — retention, deletion and portability | (A) user deletion with narrowly documented legal/audit exceptions; clear control, complex provenance handling. (B) pseudonymize and retain selected non-identifying audit records; preserves integrity but re-identification risk must be assessed. (C) fixed retention periods by data category; operationally clear but requires purpose/legal basis. | Define by data category; no blanket indefinite retention. Export/deletion/access rights must be designed together. | **Lucas required + legal input.** |
| OQ-016 — account lifecycle/business model | (A) free account, no subscription in V0; simplest initial product promise, still needs identity provider and lifecycle. (B) account with paid tiers later; requires future entitlement migration but does not require charging now. (C) defer account decision and restrict first use to local-only; avoids early account commitment but cannot deliver approved cross-device V0. | Separate technical account identity from pricing. A/B both possible; C only as an explicitly limited pre-account mode, not the complete V0. | **Lucas required.** |
| OQ-016 — account linking and multiple learners | (A) one learner per account; simpler authorization and sync isolation. (B) multiple learner profiles per account; supports family/shared account use but expands privacy, UX and authorization complexity. (C) one account per learner; simplest mapping, more account friction. | A for V0 unless a concrete multi-learner requirement is approved. | **Lucas required.** |
| OQ-013/OQ-014 — hosting, region and operational owner | (A) managed PostgreSQL/API in one selected region; less ops burden, provider and residency dependence. (B) self-managed infrastructure; more control, more maintenance and incident responsibility. (C) defer hosting until a bounded pilot; avoids premature spend but blocks hosted multi-device validation. | Compare managed hosting first; no provider, region, budget or operational owner selected. | **Lucas required** before any hosted personal data or spend; technical comparison can be prepared by ChatGPT. |
| OQ-006b — estimate persistence | (A) compute estimates locally from synchronized source evidence; offline and reproducible, may cost more client CPU. (B) server computes canonical estimates and distributes versioned projections; consistent central policy but online freshness dependency. (C) hybrid deterministic recomputation on both sides with policy/version parity; resilient but hardest to guarantee. | Keep estimates derived; prototype no algorithm until V0-004/011A and policy are applied. Prefer deterministic recomputation or versioned projections, not independently mutable estimates. | ChatGPT can design technical options; Lucas required only if learner-facing freshness/availability promise changes. Statistical policy remains a separate validated decision. |
| OQ-015 — audio assets and offline media | (A) pre-generated versioned audio in content releases; predictable offline playback and cost, larger downloads and regeneration workflow. (B) runtime TTS; smaller bundles and dynamic flexibility, online dependency/latency/provider cost. (C) hybrid pre-generate core curriculum and optional runtime synthesis; complexity but balances availability. | No choice here; content media belongs to immutable releases and must honor the separately approved TTS scope. | **Lucas required** for provider/voice/cost/offline promise; separate from persistence schema. |

### 10.1 Decisions that require Lucas

The following cannot be closed by technical design alone:

1. Whether V0 permits anonymous local study before account creation and how account linking should work.
2. The private-beta sync/security architecture is selected as application-owned API by LLP-DEC-018. Exact JWT trust configuration and account mapping remain pending; the PowerSync vendor request is no longer needed and nothing was sent.
3. The learner privacy policy: data categories, raw response/media retention, consent, sharing, deletion, retention and portability; obtain appropriate legal input.
4. Account lifecycle, one-versus-multiple learners per account and any business-model implications.
5. The promised recovery level for device loss, unacknowledged writes and backups.
6. Cross-device review-state behavior where conflicts affect the learner experience.
7. Hosting provider/region, operational ownership and spending before hosted personal-data use.

ChatGPT can continue to refine technical contracts and recommend options within these boundaries. It must not treat a recommended alternative as an owner decision. The PowerSync vendor request is no longer needed for the selected beta architecture; nothing was ever sent.

## 11. Explicit non-decisions and gates

The following remain unresolved or blocked:

- OQ-013 detailed sync, identity, authorization, conflict, idempotency, retry, convergence, recovery and migration contracts.
- OQ-014 learner privacy/legal policy.
- OQ-016 account lifecycle and business model.
- Application-owned API strict issuer/audience validation, protocol acceptance and browser durability tests. PowerSync strict issuer validation and its evaluation are no longer beta gates.
- Hosting provider, region, operations owner and cost.
- Export/import format, encryption and recovery procedure.
- Physical PostgreSQL schema, indexes, constraints, RLS and migrations.
- Own-sync endpoint contracts, per-record receipts, ordered feed/cursors, schema compatibility and acceptance tests. PowerSync stream definitions/publication membership are not required for the selected beta.
- API endpoints, request/response envelopes, cursors and acknowledgement protocol.
- Statistical estimate persistence/recomputation policy and scheduler policy.
- UX, consent, account linking, conflict resolution and recovery presentation.

Hard implementation gates remain those in V0-008: V0-001, V0-002A, V0-003A/B/D, V0-004, V0-006, detailed sync/API/privacy contracts and G-01/G-02/G-03/G-07. V0-005/V0-011A and content-governance dependencies apply wherever relevant. Approval of this design proposal would not itself satisfy those gates.

## 12. Recommended next decisions and work

1. Lucas reviews the owner decisions in Section 10, beginning with anonymous/local learner behavior, account model and privacy posture.
2. ChatGPT converts the selected owner directions into detailed OQ-013 identity, authorization, record-transfer, idempotency, conflict and recovery contracts.
3. Obtain Lucas's exact JWT issuer, audience and trusted JWKS configuration; configure no issuer values by guesswork and do not weaken issuer validation.
4. Complete own-sync acceptance testing against the API's actual authorization boundary, including wrong issuer/audience, signature, expiry, cross-learner access, idempotency, durable acknowledgements and cursor recovery.
5. Only after the protocol and privacy prerequisites, design the physical PostgreSQL schema, constraints and endpoint-level record allowlist as separate reviewed artifacts.
6. Treat export/import, backup/restore and cross-device recovery as explicit acceptance work, not assumed consequences of replication.

## 13. Verification and change boundary

This is a documentation-only logical model. It is not a schema, migration, implementation plan for Claude, or operational task.

No SQL was run or proposed for execution. No local database, publication, replication slot, WAL setting, container, volume, PowerSync configuration, secret, repository checkout or application file is changed by this design.

No vendor communication was sent. No vendor request text or destination is approved by this document.

**Approval requested:** Lucas may approve this logical model as a design baseline, request revisions, or defer it. Physical persistence/sync implementation remains separately gated and requires a new exact handoff.
