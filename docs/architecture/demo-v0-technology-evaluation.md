# Demo/V0 Technology Evaluation

Status: **Stack selected by Lucas; mandatory PowerSync acceptance gate remains before implementation.** Prepared 22/12/2026 for OQ-002 under LLP-DEC-004. The web-first PWA platform is approved by LLP-DEC-010. The selected foundation is recorded in [LLP-DEC-011](../decisions/technology-foundation.md). Contract and architecture approval is recorded in [LLP-DEC-012](../decisions/architecture-contracts-and-boundaries.md); the evaluation authorization and plan are [LLP-DEC-013](../decisions/powersync-acceptance-evaluation-authorization.md) and [the evaluation plan](powersync-acceptance-evaluation-plan.md). This document is not implementation authorization.

## 1. Executive recommendation

The strongest current direction is a **web-first, installable PWA**, with a TypeScript client and backend, PostgreSQL as the server database, and a local-first synchronization layer that preserves an application-controlled write path.

The web-first PWA target is approved by LLP-DEC-010, resolving OQ-004. Native app distribution is deferred until a concrete requirement justifies it.

For a web/PWA-first V0, the leading candidate is:

- Client: React + TypeScript + Vite, delivered as a responsive PWA.
- Local persistence and synchronization: PowerSync Web SDK with persistent OPFS-backed SQLite is recommended, subject to the bounded acceptance evaluation in §10; an application-owned transactional outbox is the fallback.
- Backend: Node.js 26 LTS + TypeScript + Fastify, organized as a modular monolith with explicit domain/application/adapter boundaries.
- Server database: PostgreSQL 18.x.
- Identity: an application-owned identity boundary compatible with a standards-based OIDC provider; do not select an identity vendor or account model here.
- Testing: Vitest for unit/component tests and Playwright for browser workflows, supplemented by real-device/browser offline and storage tests.
- Delivery: static PWA assets plus separately deployed API, sync service (if selected) and database. Hosting provider and deployment automation remain open.

This foundation was explicitly approved by Lucas and is recorded in LLP-DEC-011. The PowerSync acceptance evaluation remains a mandatory pre-implementation gate; passing it does not itself authorize implementation. The platform and stack selection do not resolve OQ-013/OQ-014 or approve V0-002B boundaries.

## 2. Decision constraints

The evaluation treats the following as hard requirements:

1. Local-first learning with backend synchronization is approved by [LLP-DEC-003](../decisions/local-first-synchronization.md). A local-only or cloud-only architecture is not an acceptable V0 foundation.
2. The stack must support core study offline, including downloaded lessons, reading/listening content, local review scheduling and durable evidence capture. See [offline-first requirements](offline-first-requirements.md).
3. Learner evidence must be attributable, traceable, versioned and protected from silent loss or reinterpretation. Observed performance, estimated ability and uncertainty remain distinct.
4. The learning domain must not depend on UI frameworks, browser APIs, a database vendor, a sync provider or an LLM.
5. The two initial language directions and later language extension must be supported without hard-coding language rules in the engine.
6. Core learning cannot depend on runtime AI. TTS-first audio is approved; ASR, learner recording and automated pronunciation scoring are not approved.
7. Privacy, accessibility, portability and offline behavior are cross-cutting requirements. Personal-data synchronization is blocked until OQ-014 is resolved.
8. No CI, automatic deployment, hosting provider, identity provider, license or business model is selected by this evaluation.

Canonical constraints: [LLP-DEC-003](../decisions/local-first-synchronization.md), [LLP-DEC-004](../decisions/demo-v0-technology-selection.md), [LLP-DEC-005](../decisions/runtime-ai-independence.md), [LLP-DEC-006](../decisions/tts-first-audio-scope.md), [architecture overview](architecture-overview.md), [requirements](../product/requirements.md).

## 3. Client/runtime alternatives

### A. Web-first PWA (approved initial platform)

Candidate: React + TypeScript + Vite, semantic browser UI, service worker, installable PWA.

**Advantages**
- One browser-delivered client for desktop and mobile browsers; no app-store dependency for the initial release.
- Direct access to semantic HTML and established browser accessibility tooling.
- Service workers and Cache Storage can support offline application assets and downloaded media; IndexedDB supports structured local data and blobs.
- TypeScript can be shared across client and backend without requiring the domain layer to depend on browser APIs.
- A native wrapper can be considered later if concrete platform requirements justify it.

**Tradeoffs and risks**
- Browser storage is origin-scoped and quota-managed. Persistence and eviction behavior must be tested on target browsers/devices; browser storage is not equivalent to an application-controlled filesystem.
- Service workers have their own lifecycle and can be terminated; correctness must not rely on an always-running background process.
- Browser APIs and background execution differ by platform. Synchronization must resume safely on foreground/reconnect, not rely exclusively on background sync.
- Native capabilities and store-distribution behavior are not equivalent to a native app.

Sources: [web.dev offline data](https://web.dev/learn/pwa/offline-data), [web.dev service workers](https://web.dev/learn/pwa/service-workers), [web.dev storage for the web](https://web.dev/articles/storage-for-the-web).

### B. Web client plus Capacitor

Candidate: the same React/TypeScript web client, packaged for iOS/Android using Capacitor, while retaining a web/PWA deployment.

**Advantages**
- Preserves a web-first codebase and adds access to native SDKs through plugins.
- Can provide store-distributed applications without replacing the web UI.
- A gradual path if later requirements need native capabilities.

**Tradeoffs and risks**
- Adds native build, signing, release, device testing and plugin maintenance.
- Native and browser execution are not identical; platform-specific behavior and plugin fallbacks need explicit testing.
- PowerSync currently lists its Capacitor SDK as beta; this is a material risk if that sync candidate is chosen.
- Does not turn a web UI into a fully native UI.

Sources: [Capacitor documentation](https://capacitorjs.com/docs), [Capacitor supported targets](https://capacitorjs.com/docs/getting-started/environment-setup), [PowerSync client SDKs](https://docs.powersync.com/client-sdks/overview).

### C. Flutter

Candidate: Flutter/Dart client with local persistence, plus an independently selected backend.

**Advantages**
- Strong mobile-first, cross-platform UI toolkit.
- Official guidance covers offline-first repository patterns and local/remote data coordination.
- Flutter supports web, Android and iOS from a shared codebase.

**Tradeoffs and risks**
- Introduces Dart as a separate client language and does not share the TypeScript domain/client ecosystem.
- Web output is a Flutter-rendered application, not a conventional semantic DOM application; browser accessibility, text selection, SEO and web interaction need validation against this product's needs.
- Flutter's documented sqflite recipe is limited to Android/iOS/macOS; web persistence requires a different implementation.
- The sync and persistence choices still need to be assembled and validated; Flutter does not remove the hard synchronization problem.

Sources: [Flutter offline-first architecture](https://docs.flutter.dev/app-architecture/design-patterns/offline-first), [Flutter web support](https://docs.flutter.dev/platform-integration/web), [Flutter SQLite persistence](https://docs.flutter.dev/cookbook/persistence/sqlite).

### D. React Native with Expo

Candidate: React Native/Expo for native mobile applications, with web as an additional target.

**Advantages**
- TypeScript/React skills and concepts can be reused.
- Expo provides a production-oriented framework and common native capabilities.
- PowerSync lists a React Native/Expo SDK.

**Tradeoffs and risks**
- It is primarily a native mobile UI model, not a browser-first PWA architecture.
- Web support does not guarantee that every native library or behavior works on the web.
- If desktop/browser access is a first-class initial requirement, it creates a more complex multi-target strategy than a conventional web app.

Sources: [React Native environment setup](https://reactnative.dev/docs/environment-setup), [PowerSync client SDKs](https://docs.powersync.com/client-sdks/overview).

### Client conclusion

The PWA is the approved initial platform under LLP-DEC-010. Native distribution remains deferred unless a concrete requirement is identified and approved.

## 4. Local persistence and synchronization

This is the highest-risk technical area. The project must not mistake a local database plus a periodic HTTP request for a complete synchronization design.

### Option 1: Application-owned sync API and transactional outbox

The client stores evidence and pending mutations locally. A durable outbox uploads idempotent commands to the application API. The API authenticates and validates each command, persists accepted source records, and returns acknowledgements and server changes. Derived learner state is versioned/recomputed according to approved domain contracts.

**Advantages:** maximum control over evidence semantics, privacy, identity, validation, versioning and conflict policy; no mandatory sync-vendor dependency.

**Tradeoffs:** the project owns retry, idempotency, checkpoints, partial downloads, schema evolution, conflict handling, recovery and observability. This is significant engineering and test scope.

### Option 2: PowerSync with PostgreSQL and an application-controlled write endpoint

PowerSync provides local SQLite-backed client SDKs and synchronization with a backend database. Its documented flow applies writes locally, queues them, and sends queued mutations to the application's backend write endpoint; the application backend remains responsible for validation and persistence. It lists JavaScript Web, React Native/Expo, Flutter, Capacitor (beta), Tauri (alpha), and other SDKs.

**Advantages:** reduces the amount of replication plumbing the project must build; local SQLite queries and upload queues are a good fit for offline study; retains a controlled backend write path; supports PostgreSQL.

**Tradeoffs:** adds a sync service, SDK and operational dependency; introduces vendor/service cost and lock-in questions; platform maturity differs by SDK; the project still must design authorization, write validation, immutable evidence, conflict behavior and recovery. The browser storage implementation and target-browser durability must be proven rather than assumed.

Sources: [PowerSync overview](https://docs.powersync.com/intro/powersync-overview), [PowerSync setup and upload flow](https://docs.powersync.com/intro/setup-guide), [PowerSync SDK matrix](https://docs.powersync.com/client-sdks/overview).

### Option 3: Electric as the primary bidirectional offline sync layer

**Not recommended for this V0 requirement at present.** Current Electric documentation describes Electric as a Postgres read-path sync engine. The PGlite sync plugin is explicitly alpha and does not yet sync local writes out or provide conflict resolution. Older ElectricSQL material describing active-active offline writes is obsolete for this current architecture and must not be used as evidence of current capability.

Sources: [Electric Next architecture change](https://electric.ax/blog/2024/07/17/electric-next), [current PGlite sync status](https://pglite.dev/docs/sync), [Electric current overview](https://github.com/electric-sql/electric).

### Sync recommendation

Evaluate PowerSync against a small but production-representative set of acceptance scenarios before choosing it. The evaluation must cover:
- durable offline writes and restart recovery;
- upload acknowledgement, retries and idempotency;
- duplicate and out-of-order mutation handling;
- server-side validation and rejected-write behavior;
- two-device concurrent changes and conflict policy;
- content/evidence version compatibility;
- account switching, sign-out and local-data isolation;
- deletion/export and privacy boundaries;
- schema migration and recovery from interrupted upgrades;
- browser quota pressure and storage persistence on supported browsers.

If PowerSync fails any evidence-integrity or platform requirement, prefer an application-owned transactional outbox over adopting an immature or mismatched sync engine. No sync provider is selected in this document.

## 5. Backend, API, identity and server data

### Backend runtime/framework

**Recommended candidate:** Node.js 26 LTS + TypeScript + Fastify, organized as a modular monolith.

Rationale: TypeScript can be shared across client and server; Node.js 26 is listed as Active LTS in the current release schedule; Fastify provides a focused HTTP layer with schema-based request validation/serialization and an encapsulated plugin model. Keep domain/application services independent of Fastify and expose them through adapters.

Tradeoffs: Fastify provides fewer prescribed application-architecture conventions than NestJS, so module boundaries, dependency rules and lifecycle conventions must be designed explicitly in V0-002B. NestJS remains a viable alternative if the project later demonstrates a need for its stronger framework conventions; it is not recommended as the default before that need exists.

Sources: [Node.js release schedule](https://github.com/nodejs/Release), [Fastify TypeScript documentation](https://fastify.dev/docs/latest/Reference/TypeScript/), [Fastify validation and serialization](https://fastify.dev/docs/latest/Reference/Validation-and-Serialization/), [Fastify plugin encapsulation](https://fastify.dev/docs/latest/Guides/Getting-Started/).

### Server database

**Candidate:** PostgreSQL 18.x.

Rationale: relational constraints and transactions suit learner identity, content versions, source evidence, review state and auditability. It is mature and supported; PostgreSQL's current documentation lists supported major versions and active minor releases.

Tradeoffs: schema design, migrations, query/index design, backup, recovery and operational ownership still require explicit work. A relational server database does not by itself define client synchronization.

Sources: [PostgreSQL 18 documentation](https://www.postgresql.org/docs/18/), [PostgreSQL versioning policy](https://www.postgresql.org/support/versioning/).

### Identity integration

Do not select an identity vendor in V0-002A. The architecture should keep authentication behind an adapter and distinguish:
- the platform's stable learner identity;
- external authentication subject/provider identity;
- per-installation device identity;
- locally generated evidence/attempt identifiers.

A standards-based OIDC integration is a reasonable compatibility target, but the account model, provider, guest-to-account linking, recovery and consent are unresolved under OQ-013, OQ-014 and OQ-016. Cross-device synchronization cannot be completed until those contracts are decided.

## 6. Testing, delivery and operations

### Testing

Candidate baseline:
- TypeScript unit and domain tests independent of browser/runtime.
- Vitest for unit and component-level tests.
- Playwright for end-to-end browser workflows, including offline/reconnect scenarios.
- Explicit browser/device coverage for storage durability, service-worker updates, audio playback and accessibility.
- Contract tests for API, sync protocol, content releases and cross-language configuration.
- No automated CI execution or workflow creation is authorized.

Playwright's service-worker-specific interception support is Chromium-only; do not treat one Chromium test run as proof of cross-browser PWA behavior. Use real target-browser runs and browser-level offline/network controls for the compatibility matrix.

Sources: [Playwright service workers](https://playwright.dev/docs/service-workers), [Vitest documentation](https://vitest.dev/guide/).

### Delivery and operations

For the PWA candidate:
- Serve versioned static client assets over HTTPS.
- Deploy the API and any sync service separately from the client.
- Keep the database private to backend/sync infrastructure.
- Make client/server compatibility and content-release identity explicit.
- Define backups, restore tests, rollback and operational ownership before a hosted pilot.
- Use manual releases until deployment automation receives separate approval.

Hosting provider, region, cost ceiling, database service, observability vendor and operations owner remain open. This evaluation does not create cloud resources or select vendors.

## 7. Cross-cutting implications

| Concern | Evaluation consequence |
|---|---|
| Evidence integrity | Prefer append-only source evidence, idempotent commands, explicit acknowledgements and versioned derived state. Never silently overwrite an observation. |
| Offline | Core study and evidence capture must work locally; background sync is an optimization, not a correctness requirement. |
| Privacy | Minimize local and synchronized personal data; do not sync real learner data until OQ-014 and required legal review are complete. |
| Accessibility | A semantic web client has a strong baseline, but all learning interactions still need keyboard, screen-reader, zoom and media-accessibility verification. |
| Language independence | Keep language configuration and language-specific services behind domain contracts; do not place language rules in UI or persistence code. |
| Audio | Use versioned, downloadable audio assets for reliable offline listening. Do not assume device/browser TTS voices are consistent curriculum assets. |
| AI | Core learning must work without an LLM or cloud AI. Optional AI remains behind replaceable adapters and review/privacy gates. |
| Portability | Export source evidence and learner-owned data in documented formats independent of the selected sync vendor. |

## 8. Recommended decision sequence

1. The web-first PWA target is approved by LLP-DEC-010; native distribution is deferred.
2. Lucas reviews the coherent React/TypeScript/Vite + PowerSync Web + Node/TypeScript/Fastify + PostgreSQL foundation in §10.
3. After Lucas approves the recommendation, run the bounded, isolated PowerSync acceptance evaluation in §10.4 before implementation. This is evaluation work, not permission to build application code or deploy services.
4. Resolve identity, synchronization and privacy contracts (OQ-013/OQ-014/OQ-016) before any real learner-data synchronization.
5. Record the final stack only after Lucas explicitly approves it. Then proceed to V0-002B after V0-003A–D domain/evidence/content contracts are reviewed and approved.

## 9. Limitations and verification status

- This is a desk evaluation based on official documentation available on 22/12/2026, not a benchmark, prototype or production compatibility test.
- Vendor documentation is evidence of documented capabilities, not independent proof of reliability, cost or suitability for this project's workload.
- Browser/device storage durability, PowerSync SDK maturity for the selected client, synchronization failure semantics, accessibility and deployment costs remain unverified.
- No framework, database, package manager, hosting service, identity provider or sync engine is selected. The platform category (web-first PWA) is approved by LLP-DEC-010.
- No application code, workspace, CI workflow, cloud resource, PR, merge or deployment is authorized or created.


## 10. Final synchronization comparison and stack recommendation

Prepared after the web/PWA target was approved by LLP-DEC-010. This section supersedes the earlier conditional platform assumption. It remains a recommendation for Lucas's explicit approval, not a technology-selection decision.

### 10.1 PowerSync Web versus an application-owned transactional outbox

| Criterion | PowerSync Web + application write API | Application-owned outbox + sync API |
|---|---|---|
| Local persistence | Managed client-side SQLite and upload queue; Web SDK uses browser storage (OPFS/other supported VFS options). | The project chooses and operates its local persistence layer (for example IndexedDB or SQLite/WASM). |
| Initial and incremental download | PowerSync Service replicates PostgreSQL changes and streams filtered data through Sync Streams/checkpoints. | The project builds snapshots, cursors/checkpoints, incremental change feeds, pagination and resumption. |
| Offline writes | SDK records local mutations and retries upload through the app's uploader. | The project builds durable outbox records, retries, backoff, ordering, acknowledgement and recovery. |
| Server authority | App API remains responsible for authentication, authorization, validation, conflict policy and committing writes. | Same responsibility; the project also owns the sync transport and replication protocol. |
| Conflict handling | Not automatic domain conflict resolution. Backend must process ordered mutations and apply the chosen policy; server-authoritative reconciliation returns canonical state. | Entirely project-defined, including concurrent writes, version checks, merges/rejections and reconciliation. |
| Evidence integrity | Can be safe if the app models evidence as immutable observations, uses idempotent commands, and preserves rejected writes; PowerSync does not supply those domain guarantees automatically. | Can be safe with the same domain rules, but all queue and replication failure modes are project-owned. |
| Partial sync | Sync Streams provide per-user/subscription filtering. | Must be designed and maintained by the project. |
| Schema evolution | PowerSync handles parts of replication/schema change; application still owns domain/content migrations and compatibility. | Project owns both local and server sync schema evolution. |
| Operations | Adds PowerSync Service and bucket storage. Self-hosting avoids managed sync processing but adds service/database operations; cloud reduces operations but adds vendor processing and recurring usage cost. | Fewer external services, but substantially more custom code, operational behavior and test surface. |
| Lock-in/portability | Moderate. Client data and backend remain PostgreSQL/SQLite-based, but sync configuration, SDK and operational model are PowerSync-specific. Export and a migration path must be designed. | Lower vendor lock-in; higher internal maintenance burden and a custom protocol that itself becomes a long-term dependency. |
| Project fit | Preferred: delegates generic replication mechanics while keeping domain decisions in the app backend. | Viable fallback if PowerSync fails a hard requirement or its operational/cost model is unacceptable. |

**Important clarification:** PowerSync is not a conflict-resolution product that automatically understands learner evidence. It records local CRUD mutations in an ordered queue. The application must implement the upload endpoint and decide how each mutation is authorized, validated, committed, rejected or reconciled. PowerSync documents that backend conflict handling is deliberately application-defined. [Client integration](https://docs.powersync.com/configuration/app-backend/client-side-integration), [handling update conflicts](https://docs.powersync.com/handling-writes/handling-update-conflicts).

### 10.2 Specific PowerSync risks and mitigations

1. **Browser persistence is not absolute durability.** The Web SDK's current release notes describe OPFS-backed SQLite options and an automatic mode that can fall back to an in-memory database when browser features are unavailable. The app must not silently treat an in-memory fallback as satisfying offline durability. Require a persistent storage mode for offline-capable sessions, verify storage initialization, request persistent browser storage where supported, surface storage failure clearly, and test Chrome/Edge, Firefox and Safari. Do not promise survival after user-cleared site data, browser profile loss or device failure. [PowerSync Web SDK 2.7.2 release notes](https://releases.powersync.com/announcements/powersync-js-web-client-sdk), [PowerSync browser database diagnostics](https://docs.powersync.com/maintenance-ops/client-database-diagnostics).
2. **Backend write path is still mandatory.** Every mutation passes through an app-owned endpoint. The backend must own identity checks, authorization, validation, idempotency, domain rules and database transactions. Do not let the client write directly to PostgreSQL. [Client-side integration](https://docs.powersync.com/configuration/app-backend/client-side-integration).
3. **Evidence should be append-only at the domain level.** A learner response observation is an immutable source fact. A correction or invalidation should create a linked superseding/retraction record with reason and actor, not silently mutate the original observation. PowerSync CRUD updates are a transport representation, not permission to make evidence mutable.
4. **Idempotency and rejection handling are critical.** The backend must identify a mutation by stable client-generated ID plus learner/device scope, enforce uniqueness transactionally, and return a canonical acknowledgement. Transient network/5xx/408/429 failures should remain retryable. Permanent validation/authorization rejection must not block the entire ordered queue forever or disappear silently: preserve the rejected mutation in a local rejected-write ledger and/or server dead-letter record, expose an actionable state, then remove it from the retry queue under a documented policy. [PowerSync write-path guidance](https://docs.powersync.com/handling-writes/overview), [PowerSync write-failure example](https://docs.powersync.com/migration-guides/mongodb-flutter).
5. **Avoid generic last-write-wins for learning evidence.** Concurrent edits to a mutable projection (for example a review-state cache) may use a versioned server-authoritative policy. Evidence observations, assessment attempts, content versions and audit history must not be resolved by last-write-wins.
6. **Authorization and data minimization must be enforced twice.** Sync Streams limit what a client receives, but their filters and JWT claims must be designed and tested against cross-account leakage. The application API must independently authorize every uploaded mutation. No personal learner-data sync until OQ-014 is resolved.
7. **PostgreSQL replication adds operational requirements.** PowerSync reads PostgreSQL logical replication/WAL and needs a replication-capable, read-scoped database role and publication. Self-hosted PowerSync also needs bucket storage (PostgreSQL or MongoDB), authentication and Sync Streams configuration. Do not select a hosting provider until logical replication support and network access are confirmed. [PowerSync setup guide](https://docs.powersync.com/intro/setup-guide), [self-hosted configuration](https://docs.powersync.com/configuration/powersync-service/self-hosted-instances).
8. **Managed service has recurring cost and third-party data flow.** Current published cloud pricing has a free tier with soft limits and inactivity deactivation, and a Pro tier starting at US$49/month; usage and higher tiers vary. This is not a cost estimate for this product. A managed service must not receive personal learner data before OQ-014/legal review. Self-hosting avoids that managed data-processing relationship but transfers uptime, upgrades, monitoring, backups and incident response to the project. [PowerSync pricing](https://powersync.com/pricing), accessed 22/12/2026.

### 10.3 Recommendation

**Recommend PowerSync Web as the V0 synchronization engine, with an application-owned command/write API and PostgreSQL as the source of truth.** Prefer self-hosting for the initial evaluation if it is operationally feasible; do not commit to PowerSync Cloud before privacy, cost and data-processing review. If self-hosting is not operationally realistic, compare the managed service's data-processing terms and cost after OQ-014.

This is preferred over a fully custom outbox because:
- the project needs reliable local persistence, initial/partial downloads, incremental replication, retries, checkpoints and multi-device convergence;
- those are generic synchronization mechanisms with a substantial failure/test surface;
- PowerSync supplies that mechanism while leaving learner-specific validation and conflict policy in the application backend;
- a custom sync protocol would increase the amount of infrastructure the project must design, implement, observe and maintain without creating a corresponding learning-product advantage.

**The recommendation is conditional on a bounded technical acceptance evaluation.** PowerSync is not approved for implementation until that evaluation passes. If it fails a hard requirement, use the application-owned outbox alternative rather than weakening evidence-integrity or offline guarantees.

### 10.4 Required acceptance evaluation before implementation

The technical spike must be isolated and non-production, use synthetic data only, and must not create cloud resources or trigger CI. It should test the current PowerSync Web SDK release against the following pass/fail scenarios:

- OPFS-backed database initializes on each supported target browser; no silent in-memory fallback is accepted for an offline-capable session.
- Offline writes survive reload and browser restart, then upload after reconnect.
- A client can download only its authorized user/content subset; cross-user and cross-device authorization tests fail closed.
- Duplicate upload of the same mutation is idempotent and produces one source record.
- Network interruption, server restart and retry do not lose or double-apply evidence.
- A permanent rejected mutation is preserved and surfaced, while the queue can make progress under the explicitly documented rejection policy.
- Two devices submit independent evidence for the same learning item; both observations survive and are visible after convergence.
- Concurrent edits to a mutable review projection follow an explicit server-authoritative version policy, not generic LWW for source evidence.
- App/content schema upgrade while offline preserves queued writes or stops safely with a recoverable migration path.
- Sign-out/account switching cannot expose the prior learner's local or synchronized data.
- Storage quota exhaustion and unavailable persistent storage produce an explicit blocked/degraded state rather than false claims of offline readiness.
- Data export can recover learner-owned source evidence independently of PowerSync's internal database representation.

The spike should report browser/version matrix, SDK version, exact test outcomes, known gaps and operational requirements. No production learner data, final sync schema, account model or cloud deployment is in scope.

### 10.5 Coherent recommended V0 foundation

Subject to Lucas's explicit approval and the acceptance gate above:

| Layer | Recommendation | Boundary |
|---|---|---|
| Platform/client | Web-first installable PWA (approved by LLP-DEC-010) | Native app distribution deferred. |
| UI | React + TypeScript | UI state and browser APIs stay outside the learning domain. |
| Frontend build/delivery | Vite; service-worker/PWA support | No hosting provider or CI selected. |
| Local data and sync | PowerSync Web SDK with persistent OPFS-backed SQLite; PowerSync Service | Require persistent storage; no silent memory fallback. |
| Backend | Node.js 26 LTS + TypeScript + Fastify, organized as a modular monolith | Application API owns commands, authorization, validation and conflict policy. |
| Server source of truth | PostgreSQL 18.x | Append-only source evidence; mutable projections are separately versioned. |
| Testing | Vitest for unit/domain tests; Playwright for browser workflows; real-browser/device storage/offline matrix | CI remains separately gated by OQ-019. |
| Identity | Application identity boundary; standards-compatible token integration | Provider/account model remains open under OQ-016; OQ-014 gates personal data. |
| Deployment | Static PWA + API + PowerSync Service + bucket storage + PostgreSQL | Hosting, region, operations owner and cost ceiling remain open. |

**Why Fastify rather than NestJS:** the V0 backend is best treated as a small modular monolith with explicit ports/adapters and a narrow HTTP layer. NestJS adds a framework/module/decorator system that is not currently justified by known team size or service complexity. Fastify is the leaner default; if the project later needs NestJS's conventions, that is a separate evidence-based change. This recommendation does not prescribe package boundaries; V0-002B must define those after domain contracts.

**Still not selected:** package manager, ORM/query builder, CSS/component library, exact PWA plugin, authentication vendor, hosting/database host, observability vendor, CI, release automation and license.

### 10.6 OQ-002 recommendation status

The complete recommendation is now submitted for Lucas's decision. OQ-002 remains open until Lucas explicitly approves or rejects the proposed foundation and the conditional PowerSync acceptance gate. The evaluation does not authorize the technical spike, application code, cloud resources or deployment.

## 11. Updated source register for the synchronization comparison

- PowerSync client-side integration and write-path responsibility: https://docs.powersync.com/configuration/app-backend/client-side-integration
- PowerSync conflict handling: https://docs.powersync.com/handling-writes/handling-update-conflicts
- PowerSync write-failure handling: https://docs.powersync.com/handling-writes/overview
- PowerSync Web SDK 2.7.2 release notes (09/12/2026): https://releases.powersync.com/announcements/powersync-js-web-client-sdk
- PowerSync browser storage diagnostics: https://docs.powersync.com/maintenance-ops/client-database-diagnostics
- PowerSync Sync Streams: https://docs.powersync.com/sync/streams/overview
- PowerSync PostgreSQL setup: https://docs.powersync.com/intro/setup-guide
- PowerSync self-hosted configuration: https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- PowerSync pricing: https://powersync.com/pricing


## 11. Owner approval update

Lucas approved the stack described in this evaluation on 22/12/2026. See [LLP-DEC-011](../decisions/technology-foundation.md) for the canonical selection, explicit boundaries and mandatory PowerSync acceptance gate. The gate is synthetic-data only, isolated/non-production, with no cloud resources or CI. V0-002B architecture boundaries remain separately subject to Lucas approval.
