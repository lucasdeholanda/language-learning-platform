# Local-First Synchronization Scope

Decision ID: LLP-DEC-003
Status: Approved
Date: 22/12/2026
Resolves: D-01 (synchronization scope); resolves the scope-selection portion of OQ-013

## Decision

The first usable V0 is local-first with backend synchronization (D-01, Option B). Core study and evidence capture must remain usable offline within the supported offline capability boundary. Learner records are stored durably on the device and synchronized with the backend when connectivity is available. Learner state must be usable across multiple devices under the approved account and privacy model.

The architecture must account for stable learner, device, and syncable-record identities from the outset. Historical evidence must not be silently lost, overwritten, duplicated, or reinterpreted during synchronization.

## Boundaries

This decision does not select an identity provider, authentication mechanism, backend framework, database, hosting provider, API schema, synchronization protocol, conflict-resolution algorithm, or operational topology. These require subsequent design and approval.

OQ-013 remains open for detailed offline capability boundaries, device/server responsibilities, upload/download semantics, retries, idempotency, duplicate detection, conflict handling, recovery, migration, and convergence guarantees. OQ-014 privacy and legal requirements remain a prerequisite for synchronizing personal learner data.

OQ-016 remains open for the broader accounts and business model. A stable cross-device learner identity is a technical requirement; it does not decide pricing, subscriptions, or account policy.

## Consequences

- V0-003A must define stable learner, device, and syncable-record identity semantics.
- V0-003B/D and V0-004 must preserve evidence and content-version history across devices.
- V0-008 must include local durable persistence and synchronization, subject to approved contracts.
- V0-025 must verify offline behavior and safe synchronization interaction.
- V0-029 must account for backend deployment and operations as well as PWA hosting.
- Synchronization implementation is blocked until the detailed contracts and privacy gates are approved.

## Alternatives considered

- Local-only with manual export/import: rejected for the first usable V0 because it does not meet the selected multi-device direction.
- Backend-dependent online-first learning: rejected because core study and evidence capture must remain available offline.

## Approval

Approved by Lucas on 22/12/2026. This decision records direction, not implementation authorization.