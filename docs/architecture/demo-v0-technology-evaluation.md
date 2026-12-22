# Demo/V0 Technology Evaluation

Status: **Evaluation proposal; no technology is selected.** Prepared 22/12/2026 for OQ-002 under LLP-DEC-004. Lucas retains approval of the product-foundation stack. This document is not implementation authorization.

## 1. Executive recommendation

The strongest current direction is a **web-first, installable PWA**, with a TypeScript client and backend, PostgreSQL as the server database, and a local-first synchronization layer that preserves an application-controlled write path.

This recommendation is conditional on Lucas approving web/PWA as the initial target platform. Target platforms remain open under OQ-004; this evaluation does not close that question or assume that a PWA satisfies future native-app requirements.

For a web/PWA-first V0, the leading candidate is:

- Client: React + TypeScript + Vite, delivered as a responsive PWA.
- Local persistence and synchronization: evaluate the PowerSync JavaScript Web SDK as the leading sync candidate; compare it against an application-owned transactional outbox and sync API before selection.
- Backend: Node.js 26 LTS + TypeScript, with NestJS as the structured application framework and its Fastify adapter as the HTTP adapter candidate.
- Server database: PostgreSQL 18.x.
- Identity: an application-owned identity boundary compatible with a standards-based OIDC provider; do not select an identity vendor or account model here.
- Testing: Vitest for unit/component tests and Playwright for browser workflows, supplemented by real-device/browser offline and storage tests.
- Delivery: static PWA assets plus separately deployed API, sync service (if selected) and database. Hosting provider and deployment automation remain open.

This is a **candidate foundation**, not an approved stack. It is not ready to implement until Lucas decides the initial platform and approves the stack. The sync engine needs a bounded compatibility and integrity evaluation before selection.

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

### A. Web-first PWA (recommended, conditional)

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

Unless Lucas identifies native mobile distribution or native-only capabilities as a V0 requirement, the PWA has the lowest initial platform and delivery complexity while meeting the currently approved offline direction. This is a platform recommendation, not a unilateral resolution of OQ-004.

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

**Candidate:** Node.js 26 LTS + TypeScript + NestJS, with the Fastify adapter evaluated as the HTTP adapter.

Rationale: the project can use TypeScript on both client and server; Node.js 26 is listed as Active LTS in the current release schedule; NestJS provides a structured TypeScript application framework and supports alternative HTTP adapters. The framework is an application-layer choice, not a reason to couple domain logic to NestJS decorators or runtime services.

Tradeoffs: NestJS adds framework conventions and abstraction. A plain Fastify service is leaner and may be preferable if the backend remains small. The choice should be made against module boundaries and testability, not benchmark headlines.

Sources: [Node.js release schedule](https://github.com/nodejs/Release), [NestJS first steps](https://docs.nestjs.com/first-steps), [NestJS framework and adapter overview](https://docs.nestjs.com/fundamentals).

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

1. Lucas decides whether web/PWA is the initial V0 target or whether native mobile distribution is required from the start (OQ-004).
2. If web/PWA-first is approved, Lucas reviews the proposed React/TypeScript/Vite + Node/TypeScript + PostgreSQL foundation.
3. Run a bounded technical evaluation of PowerSync Web against the acceptance scenarios in §4; compare with an application-owned transactional outbox. This is evaluation work, not permission to build application code or deploy services.
4. Resolve identity, synchronization and privacy contracts (OQ-013/OQ-014/OQ-016) before any real learner-data synchronization.
5. Record the final stack only after Lucas explicitly approves it. Then proceed to V0-002B after V0-003A–D domain/evidence/content contracts are reviewed and approved.

## 9. Limitations and verification status

- This is a desk evaluation based on official documentation available on 22/12/2026, not a benchmark, prototype or production compatibility test.
- Vendor documentation is evidence of documented capabilities, not independent proof of reliability, cost or suitability for this project's workload.
- Browser/device storage durability, PowerSync SDK maturity for the selected client, synchronization failure semantics, accessibility and deployment costs remain unverified.
- No technology, provider, platform, framework, database, package manager, hosting service, identity provider or sync engine is selected.
- No application code, workspace, CI workflow, cloud resource, PR, merge or deployment is authorized or created.
