# V0-002B — Architecture and Package Boundaries

Status: **Architecture proposal — based on selected stack and V0-003A–D proposals; Lucas approval required**
Ticket: V0-002B
Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-003, LLP-DEC-008, LLP-DEC-009, LLP-DEC-011; V0-003A–D; LLP-ARCH-012; OQ-013/OQ-014/OQ-016

## 1. Purpose and boundary

This proposal defines logical responsibilities, dependency direction, adapter boundaries and a candidate package layout for the selected React/TypeScript/Vite PWA, PowerSync Web, Node.js 26/TypeScript/Fastify modular monolith and PostgreSQL 18.x stack.

It is a design proposal, not implementation authorization. Lucas must approve the final boundaries before V0-006 or technology-dependent implementation. It does not select a package manager, ORM, identity provider, hosting, UI component library, CI, deployment topology or exact persistence schema.

## 2. Architecture principles

1. The learning domain is the source of domain meaning and invariants; it does not import framework, browser, database, sync or AI packages.
2. Application use cases orchestrate domain behavior through ports/interfaces; they do not depend on concrete adapters.
3. Adapters implement ports and translate external representations into domain/application contracts.
4. Client and server may share technology and contract definitions, but must not share browser/server runtime dependencies or create circular imports.
5. Local-first operation is a client capability; backend authorization and domain validation remain authoritative for server acceptance.
6. PowerSync replication is not the domain model, authorization system, conflict policy or evidence-validity policy.
7. Source observations are durable and append-only; estimates and summaries are derived and rebuildable.
8. UI presentation and user interaction remain outside the learning domain. All learner-facing UX remains subject to Lucas approval.
9. No runtime LLM/provider is required for core learning.
10. Personal learner-data synchronization remains blocked by OQ-014; identity/account behavior remains open under OQ-016.

## 3. Logical components

### 3.1 PWA client

**Presentation/UI**
- React components, routes, accessibility semantics and view state.
- Translates user interaction into application commands and renders application results.
- Does not implement proficiency aggregation, evidence eligibility or synchronization policy.
- Must not write directly to PowerSync tables from arbitrary components.

**Client application/use-case layer**
- Coordinates study flows, activity execution, attempt lifecycle, review actions, content access and local commands.
- Calls domain services and client-side ports.
- Owns UI-independent orchestration only where it is genuinely client-specific (e.g. foreground/offline state).

**Learning domain**
- Technology-neutral entities, value semantics, invariants and pure domain policies.
- Covers attempts, evidence, estimates, review-state semantics and content references as approved by V0-003A–D and dependent contracts.
- No React, DOM, service worker, IndexedDB/OPFS, PowerSync, HTTP, Fastify, PostgreSQL or provider imports.

**Client adapters**
- PowerSync adapter for local query/transaction and sync integration.
- Browser platform adapter for service worker, storage capability/quota, media/cache and online/foreground signals.
- Network adapter for application API calls.
- Identity/session adapter only after OQ-016 is decided.
- Adapter failures are translated into explicit application-level outcomes; they must not silently degrade durable storage.

### 3.2 Backend modular monolith

**HTTP/API adapter (Fastify)**
- Route registration, request/response schema validation, serialization, authentication integration hooks and transport error mapping.
- No domain rules in route handlers.
- Every learner-scoped operation obtains an authenticated principal and resolves/authorizes the learner context through application services.

**Application/use-case layer**
- Commands/queries for accepted source records, evidence validation, content/release access, estimate derivation and other approved use cases.
- Enforces authorization and transaction boundaries by invoking domain services and persistence ports.
- Owns idempotency processing and explicit rejection/retry classification at the application boundary.

**Domain layer**
- Same technology-neutral domain semantics as the client where safe to share.
- Server remains authoritative for acceptance of synchronized records and domain invariants.
- No framework/database/sync-provider dependency.

**Persistence adapters**
- PostgreSQL adapter for authoritative server records, transactions, constraints and migrations.
- PowerSync source/replication integration configured against the approved server data model after OQ-013 design.
- Outbox/inbox or equivalent durable processing boundaries where needed, specified in the detailed sync design rather than assumed here.

**Integration adapters**
- Identity provider adapter after OQ-016.
- Optional TTS or other external services behind ports and later approvals.
- No optional AI dependency in core learning.

## 4. Dependency direction

Permitted direction:

- UI → client application/use cases → domain contracts.
- Client adapters → client ports/contracts and external SDKs.
- Backend HTTP adapter → backend application/use cases.
- Backend application/use cases → domain + outbound ports.
- Backend persistence/integration adapters → outbound ports and external systems.
- Shared contract package → domain-neutral identifiers and versioned boundary contracts only, not concrete SDKs.

Forbidden direction:
- Domain → UI, React, browser APIs, PowerSync, Fastify, PostgreSQL, ORM, network client or AI SDK.
- Domain → application layer.
- UI component → direct SQL/PowerSync table mutation bypassing application command/invariant boundaries.
- Fastify route → direct database query bypassing application services.
- Sync transport → direct mutation of domain meaning or evidence history without server-side validation.
- Client-only modules imported into server runtime or vice versa.
- Cross-module imports into another module's internal persistence implementation.

## 5. Candidate logical modules

These are responsibility boundaries, not final directory/package names:

| Module | Owns | Does not own |
|---|---|---|
| Learner identity/context | Learner reference resolution and context boundaries | Login provider choice, credentials, account pricing |
| Language configuration | Language pair, variety and capability declarations | Hard-coded language-specific engine branches |
| Curriculum/content | Content identity/version/release references and validation metadata | Authoring tool or external content rights decisions |
| Activity execution | Activity lifecycle and attempt orchestration | Evidence aggregation algorithms |
| Assessment/evidence | Assessment specification, response observations, provenance and validity hooks | UI rendering or unapproved scoring methods |
| Learner state | Estimate contracts, traceability and policy-versioned derived state | Unvalidated statistical model or CEFR mapping |
| Review scheduling | Review target/state and scheduler port | A selected algorithm before OQ-007 |
| Synchronization | Transport, idempotency, retry, checkpoint and reconciliation adapters | Domain authorization or evidence validity |
| Identity/security | Principal-to-learner mapping, authorization and session adapters | Unapproved identity vendor/account model |
| Content delivery | Release compatibility, download and cache orchestration | Approval of content that failed review gates |

Modules may be combined initially where scope is small, but the ownership/dependency rules remain enforceable.

## 6. Candidate repository/package layout

A monorepo is recommended to keep the PWA and modular-monolith backend coordinated while preserving deployable/runtime boundaries. Exact paths and package manager remain subject to V0-006.

Candidate logical layout:

- client PWA: UI, client application/use cases, browser adapters and PowerSync adapter;
- server API: Fastify composition root, HTTP routes and server application wiring;
- domain: technology-neutral learning-domain contracts and policies;
- shared contracts: versioned boundary types/identifiers only where they are genuinely shared;
- content contracts/fixtures: versioned test fixtures and schemas when V0-007 approves them;
- tests: domain, adapter contract, integration and browser acceptance suites.

Do not create packages merely to mirror every noun. Package boundaries should follow ownership, dependency direction and test/deployment needs. The exact directory tree, package manager, workspace tool, build orchestration and module format are Open until V0-006.

## 7. Local persistence and synchronization boundary

- PWA UI invokes application commands; the client application layer coordinates domain operations and local persistence through ports.
- PowerSync is the selected local persistence/replication candidate only after the mandatory acceptance gate passes.
- OPFS-backed SQLite must be persistent for supported offline-capable sessions. No silent in-memory fallback may satisfy durability claims.
- The backend application API is the authoritative write boundary for domain validation, authorization, idempotency and conflict policy.
- Replication filters/streams control which records are downloaded but do not independently authorize client writes.
- Source evidence/attempt records are append-only. Conflicts must preserve evidence and produce explicit reconciliation/rejection outcomes; no generic last-write-wins.
- Retry of a record reuses stable source identity and idempotency key.
- Personal learner data must not sync until OQ-014 is resolved.
- Exact sync protocol, account isolation, stable device identity, cursor/checkpoint, conflict, rejection/dead-letter, recovery and migration behavior remain OQ-013.

## 8. Testing boundaries

- Domain unit tests: pure logic, no browser, network, database or framework.
- Application/use-case tests: ports replaced by deterministic fakes; verify authorization/idempotency orchestration.
- Adapter contract tests: PowerSync, PostgreSQL and HTTP adapters conform to declared port behavior.
- Backend integration tests: PostgreSQL transaction/constraint and Fastify transport behavior in an explicitly controlled local test environment.
- PWA browser tests: Playwright across the approved browser/device matrix; offline reload, OPFS persistence, quota/error behavior, service-worker lifecycle and update compatibility.
- Synchronization acceptance tests: synthetic data only until privacy and sync contracts are approved; PowerSync gate is separate and mandatory.
- No CI or GitHub Actions is authorized. Commands are local/manual and require a separately approved execution handoff.

## 9. Open decisions and hard gates

- OQ-013: detailed sync/identity/record semantics, conflict/retry/idempotency/recovery/migration.
- OQ-014: privacy/legal, retention, consent, deletion, sharing and portability before personal-data sync.
- OQ-016: account model and identity provider.
- Hosting/provider/region/operational owner/cost: Lucas gate.
- OQ-018: accessibility standard and interface language; UX decisions remain Lucas's.
- OQ-007: scheduler algorithm and validation.
- OQ-005: CEFR mapping.
- V0-004 and V0-011A: evidence policy and applicability contracts.
- PowerSync synthetic acceptance gate in LLP-DEC-011.
- V0-006: exact workspace/package paths and enforceable tooling.

## 10. Approval and implementation boundary

This proposal is ready for Lucas's architecture-boundary review, subject to approval of V0-003A–D. The independent consistency review LLP-ARCH-012 found no internal blocker in those contracts but identified significant dependencies listed in that review.

**Lucas must explicitly approve or request changes to these final architecture and package boundaries.** Until then:
- V0-006 and technology-dependent implementation remain blocked;
- no repository workspace, package, application code, CI, cloud resource or deployment is authorized;
- the PowerSync evaluation may only proceed as a separately approved synthetic-data, isolated non-production task;
- OQ-014/OQ-016/OQ-013 and hosting gates remain open.
