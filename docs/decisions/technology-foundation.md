# Demo/V0 Technology Foundation

Decision ID: LLP-DEC-011
Status: Original selection; PowerSync portion superseded for the private beta by LLP-DEC-018
Date: 22/12/2026
Resolves: OQ-002
Related: LLP-DEC-004, LLP-DEC-010, V0-002A

## Decision

Lucas approved the following technology foundation for the demo/V0 and intended product evolution:

| Concern | Selected technology |
|---|---|
| Initial platform | Responsive, installable web-first PWA; browser use on desktop and phones, installed or not |
| Client UI | React + TypeScript |
| Client build tooling | Vite |
| Local database and synchronization | Application-owned versioned HTTP sync protocol; durable client persistence/outbox adapter remains to be selected and tested |
| Backend runtime | Node.js 26 LTS + TypeScript |
| Backend HTTP framework | Fastify, organized as a modular monolith |
| Server database | PostgreSQL 18.x |
| Testing | Vitest and Playwright, supplemented by real-browser/device storage and offline tests |

The initial platform decision is also recorded in [LLP-DEC-010](web-first-pwa.md). Native app distribution remains deferred until a concrete requirement justifies it.

## Historical PowerSync acceptance gate — superseded for the private beta

PowerSync is the selected intended synchronization technology, but it is **not authorized for implementation until a bounded technical acceptance evaluation passes**. The evaluation must:

- use synthetic data only;
- run locally or in an otherwise isolated non-production environment;
- create no cloud resources, paid services, production accounts or external learner-data flows;
- trigger no CI or GitHub Actions;
- verify persistent OPFS-backed storage in the supported desktop and mobile browser matrix, including reload/restart durability and explicit handling of unsupported storage or quota failure;
- verify offline writes, reconnect/retry, idempotency, rejected-write recovery, account/data isolation, multi-device convergence, schema evolution and evidence-history preservation;
- record exact browser/OS versions, SDK version, commands, test results, limitations and pass/fail evidence.

An in-memory fallback must never be represented as satisfying the offline durability requirement. A browser or device that cannot meet the accepted persistence requirements must be explicitly unsupported or have a separately approved safe behavior; it must not silently degrade while claiming durable offline operation.

If the gate fails, do not implement against PowerSync. Return to Lucas with the failure evidence and a comparison of remediation versus the application-owned synchronization fallback. A failed gate does not automatically authorize a replacement provider.

## Architecture constraints

- The learning domain and application use cases remain independent of React, browser APIs, Fastify, PowerSync and PostgreSQL.
- The backend remains authoritative for identity binding, authorization, domain validation, idempotency, and domain conflict policy.
- PowerSync transport/replication behavior does not replace application authorization or domain validation.
- Evidence observations are append-only. Corrections and invalidations are represented by auditable superseding records; no generic last-write-wins policy may erase or reinterpret evidence.
- No personal learner data may be synchronized until OQ-014 is resolved and its privacy/legal gate is approved.
- The selected stack does not select an identity vendor, hosting provider, region, package manager, ORM, UI component library, analytics provider or CI system.
- PostgreSQL 18.x is the selected server database major version; deployment topology, extensions, schema and operations remain for later design.
- The use case includes browser access on desktop and phones, both installed and non-installed. Browser/device support must be declared and tested rather than inferred from the word “PWA”.

## Alternatives considered

The evaluation in [demo-v0-technology-evaluation](../architecture/demo-v0-technology-evaluation.md) compares web/PWA, Capacitor, Flutter and React Native/Expo; PowerSync and application-owned synchronization; backend alternatives; and database/testing considerations. The selected combination is the recommendation approved by Lucas, not a claim that every operational detail has been resolved.

## Consequences and remaining gates

- OQ-002 is resolved.
- OQ-013 remains open for detailed identity, synchronization, conflict, retry, idempotency, recovery and migration contracts.
- OQ-014 remains a hard gate before personal learner-data synchronization.
- OQ-016 remains open for accounts/business model; no identity vendor or account policy is selected.
- Hosting and operational ownership remain Lucas's gate.
- V0-002B architecture/package boundaries and V0-003A–D contracts were approved under LLP-DEC-012. V0-006 design is unlocked; workspace implementation remains separately gated.
- The PowerSync-specific gate and authorization in LLP-DEC-013 are closed as unnecessary for the selected private-beta path. Do not run remaining PowerSync evaluation tasks for this beta. The own-sync design and acceptance gates are separate; this record does not authorize implementation.

## Approval

Approved by Lucas on 22/12/2026. This record captures the owner's explicit selection and the conditions attached to it. It does not authorize application implementation, cloud resources, deployment, CI, PR or merge.
