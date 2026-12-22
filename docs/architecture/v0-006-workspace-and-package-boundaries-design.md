# V0-006 — Workspace and Package Boundaries Design
Work item: LLP-ARCH-014 — V0-006 workspace/package boundary design

Status: **Approved design baseline — npm workspaces selected; implementation not authorized**
Ticket: V0-006 · Date: 22/12/2026
Related: LLP-DEC-011, LLP-DEC-012, LLP-DEC-014; V0-002B; V0-003A–D; LLP-ARCH-012; OQ-013/OQ-014/OQ-016/OQ-018

## 1. Purpose and authorization boundary

Translate the approved V0-002B logical architecture into a concrete proposed repository workspace, package responsibilities, dependency enforcement and developer workflow.

This is design only. It does not create directories, packages, manifests, lockfiles, source code, tests or scripts. It does not authorize dependency installation, local checkout changes, local services, CI, GitHub Actions, PR, merge or deployment.

## 2. Design constraints

- Learning-domain code is framework-, browser-, database-, network- and provider-independent.
- Client and server have separate composition roots and runtime-specific adapters.
- Only technology-neutral contracts may be shared across browser/server boundaries.
- Fastify routes call server application use cases; they do not query PostgreSQL directly.
- React components call client application use cases; they do not issue arbitrary PowerSync SQL or mutate replicated tables directly.
- PowerSync is not authorization, domain validation or evidence eligibility.
- Source attempts and evidence remain append-only; derived estimates are rebuildable.
- No personal learner data is synchronized until OQ-014 is resolved.
- No identity vendor is assumed while OQ-016 remains open.
- UI, accessibility presentation, visual language and learner-facing flows remain Lucas-approved UX decisions.
- No CI or automation is included.

## 3. Recommended repository layout

A small monorepo is recommended. Keep the number of independently versioned packages low; logical modules can initially be folders within the server/client apps rather than separate packages.

~~~text
/
  apps/
    web/
      src/
        app/                 # React composition, routes, view state
        application/         # client use cases and client-side ports
        adapters/
          browser/           # service worker, storage, lifecycle
          powersync/         # local database and sync adapter
          http/              # application API client
        ui/                  # presentation components only
      public/                # static PWA assets and web manifest
      tests/browser/
    api/
      src/
        composition/         # Fastify startup and dependency wiring
        http/                # routes, schemas, transport mapping
        application/         # server use cases and transaction orchestration
        adapters/
          postgres/          # persistence implementation
          powersync/         # source/replication integration
          identity/          # only after OQ-016
        modules/             # bounded domain/application modules
      tests/integration/
  packages/
    domain/
      src/                   # pure entities, value semantics, invariants
      tests/
    contracts/               # conditional shared IDs and boundary contracts
      src/
      tests/
  docs/
  package.json               # workspace root, only after approval
  package-lock.json          # only if npm is selected
  tsconfig.base.json
~~~

The exact directory names are proposed. The domain package is the only shared runtime package initially. The contracts package should exist only if concrete client/server sharing warrants it; do not create it for speculative reuse. Content schemas/fixtures remain outside this initial layout until V0-007. Do not create a generic shared/common/utils dumping ground.

## 4. Package and module ownership

| Unit | Owns | May depend on | Must not depend on |
|---|---|---|---|
| domain package | Domain entities, value objects, invariants and pure policies | TypeScript primitives only | React, DOM, Fastify, PowerSync, SQL clients, ORM, browser APIs, network or AI SDKs |
| contracts package (conditional) | Stable IDs and versioned cross-boundary DTO/event contracts | TypeScript primitives and domain-neutral types | Runtime adapters, UI, framework types, DB rows |
| web app | PWA UI, client use cases, browser and PowerSync adapters | Domain/contracts, React/Vite, browser SDKs | Server internals, direct DB clients, API server modules |
| API app | Fastify transport, server use cases, authorization and persistence orchestration | Domain/contracts, Fastify, PostgreSQL adapter, approved integrations | React/DOM/browser packages, client adapters |
| tests | Layer-specific fixtures and verification | Unit under test and approved test tools | Reversed production dependency direction |

Do not share application use cases between browser and server merely to avoid duplication. Share domain meaning, not runtime orchestration. The server re-validates every accepted mutation.

## 5. Dependency rules

Required directed graph:

~~~text
web UI -> web application -> domain + conditional contracts + client ports
web adapters -> client ports + external SDKs
API HTTP adapter -> API application -> domain + conditional contracts + server ports
API adapters -> server ports + external SDKs
~~~

Mandatory prohibitions:
- domain imports from any app or adapter;
- web imports from API source or server-only dependencies;
- API imports from React, DOM, service worker or browser adapters;
- UI-to-PowerSync direct writes that bypass application commands;
- Fastify route-to-PostgreSQL direct access;
- adapter-to-adapter coupling that bypasses an application port;
- circular package dependencies;
- shared DTOs containing ORM entities, SQL row types or framework request/response objects.

## 6. TypeScript and build configuration proposal

- Strict TypeScript settings, including strict, noUncheckedIndexedAccess, exactOptionalPropertyTypes and noImplicitOverride, subject to compatibility review.
- ESM consistently across Node and browser packages; avoid dual CJS/ESM output unless a concrete dependency requires it.
- Explicit package entry points/exports; no cross-package relative source imports.
- TypeScript project references only where they simplify build ordering; no build orchestrator without measured need.
- Separate browser and Node compiler environments. Browser code must not inherit Node globals/types; server code must not inherit DOM globals.
- Generated output stays outside source directories; do not import another package's build artifacts from its source tree.
- Runtime validation at HTTP boundaries is mandatory. The exact schema-validation library remains open.

## 7. Package manager proposal

**Decision: npm workspaces initially, approved by Lucas on 22/12/2026 under LLP-DEC-014.** Node.js 26 LTS includes npm, and one root lockfile/native workspace support should be sufficient for two applications and one or two internal packages. This avoids an additional package-manager bootstrap.

Tradeoffs: pnpm offers stricter dependency isolation and efficient storage, and may be preferable if workspace complexity or dependency hygiene becomes material. npm workspaces do not enforce architecture by themselves; import-graph checks remain necessary. This selects the initial package manager for V0-006 design/implementation planning; it does not authorize workspace creation, dependency installation, a lockfile, local checkout changes or application implementation.

## 8. Boundary enforcement proposal

1. TypeScript project/package references and explicit package exports for compile-time boundaries.
2. ESLint restricted-import rules for simple forbidden imports.
3. A dependency-graph checker (candidate: dependency-cruiser) for package-level cycles and forbidden edges.
4. Domain unit tests that run in Node without DOM, browser storage, network, database or framework setup.
5. Adapter contract tests proving PowerSync/PostgreSQL/HTTP adapters satisfy application ports.
6. Playwright browser tests for PWA behavior, separate from pure domain tests.

These tools are proposals. Compare maintenance cost and compatibility during V0-006 implementation planning; this document installs nothing.

## 9. Test and developer workflow

Required layers: domain unit tests; client/server application tests with fake ports; adapter contract tests; Fastify plus isolated PostgreSQL integration tests; Playwright browser acceptance tests for install/update/offline/OPFS/multi-tab behavior; and the separate synthetic-data PowerSync acceptance suite.

Proposed local script names (not existing commands): typecheck, lint, test:unit, test:integration, test:e2e and build. Exact commands must be verified against the selected package manager and actual configuration before a runner handoff. No command is claimed to exist today. No CI or GitHub Actions is authorized.

## 10. Open decisions and dependencies

- Exact V0-006 implementation plan and separate implementation authorization.
- Browser/device evaluation matrix is approved as a test target under LLP-DEC-014, not a final support promise. Exact support claims remain subject to evaluation results and OQ-018 accessibility/interface-language decisions.
- OQ-013: stable sync identities, upload/download protocol, idempotency, conflict/rejection/recovery, checkpoints and migration.
- OQ-014: privacy/legal approval before personal learner-data sync.
- OQ-016: account/identity provider and lifecycle.
- V0-004: evidence validity, quality, independence and correction.
- V0-011A: construct/dimension applicability.
- V0-005: content review roles and workflow; OQ-008/OQ-009/OQ-011.
- V0-007: content authoring and build pipeline.
- Hosting, region, operations, ORM, UI library and CI remain undecided.

## 11. Acceptance and status

V0-006 design acceptance requires a layout mapped to V0-002B, explicit allowed/forbidden dependencies, documented package-manager alternatives, boundary-enforcement/test strategy, and developer commands clearly labelled as proposals until implemented and verified. No workspace files, manifests, lockfiles, dependencies, services or CI are created.

**Status: design baseline approved by Lucas under LLP-DEC-014.** No workspace or application implementation is authorized. V0-006 implementation remains separately gated after this design is approved and the local execution handoff is explicitly authorized.