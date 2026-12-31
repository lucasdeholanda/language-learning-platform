# Architecture Overview

Status: Draft architecture overview reconciled with the approved beta decisions through LLP-DEC-035. Canonical decision records control where this summary differs. Approved design does not authorize implementation.

## Current selected architecture

- **Client:** React + TypeScript + Vite installable PWA.
- **API:** application-owned Node.js 26 + TypeScript + Fastify modular service.
- **Database:** PostgreSQL 18.x.
- **Synchronization:** application-owned sync protocol and client packages; PowerSync is superseded for the beta and is not an active dependency.
- **Workspace:** npm workspaces, including the `sync-protocol` and `sync-client` packages.
- **Hosting:** local development remains free. When external testers are onboarded, the approved topology is one small paid VPS, with Fastify serving the PWA and connecting to PostgreSQL on the same origin. Deployment is manual; CI is deferred.
- **Authentication:** the long-lived refresh credential is stored only in an HttpOnly, Secure, SameSite=Strict cookie restricted to session endpoints. A short-lived 15-minute access token is returned to the page, held in memory and sent as Bearer. The service worker must not cache authentication responses. This is not cookie authentication for every API request.

Canonical records: [DEC-019](../decisions/identity-and-account-lifecycle.md), [DEC-022](../decisions/hosting-and-runtime-topology.md), [DEC-024](../decisions/npm-workspaces-and-sync-packages.md), [DEC-025](../decisions/pwa-offline-and-browser-support.md), [DEC-035](../decisions/local-compose-and-ci-policy.md).

## Required capabilities

Derived from [learning model](../pedagogy/learning-model.md) and [product requirements](../product/requirements.md):

| Capability | Source of requirement |
|---|---|
| Preserve append-only evidence and traceable learner progress | [DEC-034](../decisions/minimal-append-only-evidence-and-proficiency.md) |
| Deliver and sequence curriculum content with provenance | [curriculum design](../pedagogy/curriculum-design.md) |
| Support language-specific behavior through declared capabilities | [language-agnostic design](language-agnostic-design.md) and [DEC-033](../decisions/minimal-language-capability-boundary.md) |
| Work offline for one explicitly downloaded lesson | [DEC-025](../decisions/pwa-offline-and-browser-support.md) |
| Synchronize learner records through the application-owned protocol | [DEC-019](../decisions/identity-and-account-lifecycle.md) and the sync protocol design |
| Provide written productive work with manual feedback | [DEC-027](../decisions/written-production-and-manual-feedback.md) |

## Domain and evidence constraints

1. Evidence is append-only; do not rewrite historical evidence to represent corrections.
2. Proficiency states Limited, Moderate and Strong apply at the skill-dimension level. They are not evidence-strength labels.
3. Do not produce numeric learner grades, automated rubric scores or overall learner-facing CEFR proficiency claims.
4. CEFR may still be referenced for curriculum objectives and alignment; this does not authorize a learner proficiency claim.
5. Written productive work receives manual feedback. Rubric dimension names remain open under DEC-027.
6. The fixed 1/3/7/14/30-day review schedule is approved. Failure/reset behavior remains open under DEC-032.
7. Core learning must not depend on runtime LLM/cloud AI. The AI tutor is deferred until tester feedback identifies a concrete educational problem and a separate decision is made.

## PWA and browser constraints

- One explicitly downloaded lesson must be fully usable offline.
- A new app version waits for learner confirmation before activation.
- The service worker delivers the app shell; IndexedDB owns local learner records, cursor and outbox; the sync client owns synchronization; the service worker never caches authentication responses.
- Chrome on Windows and Android, and Safari on iOS, are supported targets. Firefox is best-effort.
- The PWA bootstrap must pass `navigator.locks` to the IDB/sync coordination layer where available. Without Web Locks, the app must enforce a one-active-tab policy; BroadcastChannel alone is not a correctness primitive. Real-browser two-tab refresh and cross-tab storage tests remain P1 PWA acceptance gates.

## Privacy and operations

OQ-014 remains a hard gate before real personal learner data. The approved four-week pilot plan does not waive that gate. Before external testers, the required hosting and privacy prerequisites must be satisfied.

The local Compose topology is PostgreSQL-only, with Fastify running on the host. Deployment assumptions for the current server design include a single instance, in-memory rate limiters/Argon2 gate, trusted proxy header overwriting when `trustProxy` is enabled, a stable shared cursor-key ring, and an unpruned change feed while snapshot recovery may be needed.

## Not yet decided or accepted

- OQ-014 learner privacy/legal details and authorization for real learner data.
- Hosting provider, actual budget, deployment/rollback procedure and operational owner.
- Exact rubric dimensions under DEC-027.
- Failure/reset behavior under DEC-032.
- Browser integration and PWA acceptance, including real-browser multi-tab behavior.
- Independent qualified content review and rights clearance for normal releases.
- Formal effectiveness-evaluation protocol and external measures.

The server implementation has passed the supplied source-level review, but the reported test suite has not been independently executed here. The PWA and browser integration gates remain outstanding. No implementation, commit, deployment, pilot or CI authorization is implied by this document.
