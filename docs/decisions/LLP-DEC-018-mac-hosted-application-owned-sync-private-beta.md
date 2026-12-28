# LLP-DEC-018 — Mac-hosted Application-Owned Sync for the Private Beta

**Decision ID:** LLP-DEC-018  
**Status:** Approved architecture selection and four operational defaults; implementation plan and remaining identity/protocol/browser gates remain open  
**Superseded in part by:** [LLP-DEC-022](hosting-and-runtime-topology.md) (28/12/2026): the Mac-hosted topology and Tailscale assumption no longer apply to the beta. The application-owned sync API, PostgreSQL 18.x and removal of PowerSync remain. This record is preserved as historical evidence.  
**Date:** 26/12/2026  
**Approver:** Lucas  
**Resolves:** Beta sync/hosting selection under OQ-013 and V0-029  
**Supersedes:** The conditional PowerSync selection in LLP-DEC-011 and the PowerSync-based hosting shortlist in V0-029, for this private beta only  
**Preserves:** LLP-DEC-003, LLP-DEC-010 and LLP-DEC-012  
**Related:** LLP-DEC-013, LLP-DEC-014, OQ-013, OQ-014, V0-008

## 1. Three-to-four-line summary for Lucas

The private beta will run on the MacBook M1 using an application-owned Node.js/TypeScript sync API (Fastify) and PostgreSQL 18.x.  
PowerSync is removed from the beta architecture; the API itself will validate JWT signatures, exact issuer and audience, expiry and required claims.  
Cloudflare Workers/D1 remains a later hosting/data-layer option, not the selected beta setup.  
This approves the architecture choice and the four owner defaults in §6.1–6.4. It does not authorize implementation, local changes, account creation, Tailscale configuration, backup configuration, real personal data or deployment.

## 2. Approved decision

For the private beta, select:

- **Host:** Lucas's MacBook M1 (8 GB RAM), subject to explicit acceptance of its availability and operational limitations.
- **API:** application-owned Node.js 26 LTS + TypeScript + Fastify modular monolith.
- **Server database:** PostgreSQL 18.x.
- **Synchronization:** application-owned, versioned HTTP pull/push protocol; the API owns authentication, authorization, idempotency, durable upload receipts, ordered download checkpoints, conflict rules and change-feed persistence.
- **Client direction:** retain the approved React + TypeScript + Vite PWA and local-first client storage direction. The exact client persistence/outbox implementation and browser support matrix remain subject to design and acceptance.
- **Later alternative:** Cloudflare Workers + D1 may be evaluated as a future host/database adapter if the Mac becomes unsuitable. It is not part of the beta selection.

PowerSync is not used in this beta. The conditional PowerSync selection in LLP-DEC-011 is superseded for this scope. The earlier V0-029 shortlist of Fly.io/Vultr hosting for the PowerSync topology is superseded for this beta; it remains historical research and may inform a later conventional-host decision.

## 3. Effect on existing approved decisions

- **LLP-DEC-003 — retained.** The product remains local-first with backend synchronization. Stable learner, device and record identities remain required.
- **LLP-DEC-010 — retained.** The product remains a web-first PWA.
- **LLP-DEC-012 — retained.** Domain and application boundaries remain independent of Fastify, PostgreSQL, browser APIs and the sync transport. The implementation adapter and protocol contract will be application-owned.
- **LLP-DEC-011 — partially superseded.** React/TypeScript/Vite, Node.js/TypeScript/Fastify, PostgreSQL and the architectural constraints remain applicable. PowerSync Web/OPFS-backed PowerSync replication is removed from the private-beta selection and replaced by the application-owned protocol. This does not silently select a new client persistence library or waive browser durability testing.
- **LLP-DEC-013 — no longer required for this beta.** Its PowerSync-specific acceptance authorization is closed as an unused authorization for the selected beta path. Do not execute remaining PowerSync-specific evaluation tasks for this beta. It remains an accurate historical record of the earlier bounded authorization; it does not authorize any own-sync implementation.
- **V0-029 — superseded for this beta.** The Mac host is selected as the temporary beta host. The former Fly.io/Vultr + PowerSync shortlist is not the beta hosting plan. Revisit a paid Brazil-region host if Mac availability or operational constraints become unacceptable.
- **OQ-013 — design advanced, not closed.** The application-owned protocol design is published separately. Its details, acceptance criteria and owner defaults remain open until reviewed and approved.
- **OQ-014 — remains a hard gate.** No personal learner data may be stored or synchronized until privacy/legal requirements are resolved and approved.

## 4. PowerSync vendor request

The proposed vendor request concerning issuer validation is **closed as no longer needed for the selected beta architecture**. Nothing was ever sent to the vendor. Do not send a request. This is not a claim that PowerSync has added issuer validation; it is simply no longer relevant to the chosen beta path.

## 5. Protocol design

The application-owned protocol is specified in [Application-owned Sync Protocol — Mac Private Beta Design](../architecture/application-owned-sync-protocol-design-2026-12-26.md).

Its design covers:
- stable principal, learner, device, record and mutation identities;
- API-side JWT signature/JWKS, exact `iss` and `aud`, expiry, token-purpose and authorization checks;
- per-record idempotent uploads, transactionally committed change events and durable per-mutation acknowledgements;
- ordered pull pages, opaque scope-bound cursors, snapshot high-water marks, tombstones and client-side atomic checkpoint advancement;
- append-only evidence, version-checked mutable records and explicit conflicts rather than generic last-write-wins;
- schema evolution, export, restore and portability to a conventional VPS or a later Cloudflare adapter.

This protocol is a design proposal, not an implementation authorization. The exact issuer, audience, JWKS endpoint and token profile are not yet known and must be supplied by Lucas before the API can be configured.

The proposed gated implementation sequence, including prototype review, identity, server sync, client durability, backup/restore and Mac deployment gates, is recorded in [Mac Beta Sync API — Architect-Approved Implementation Plan](../architecture/mac-beta-sync-api-implementation-plan-2026-12-26.md). It is a plan proposal awaiting Lucas's approval; it does not authorize implementation.

## 6. Remaining Lucas decisions

Each item below is still pending. The recommendation is a proposal, not an inferred approval.

### 6.1 Private network access — APPROVED BY LUCAS (26/12/2026)
**Decision:** Tailscale-only access for the closed beta. Do not expose the Mac API directly to the public internet or configure router port-forwarding.  
**Summary:** Every tester must be invited to the tailnet and have Tailscale installed. This reduces public attack surface but adds setup friction and makes access dependent on the private network. Tailscale does not replace JWT validation or application authorization. No Tailscale setup or invitation is authorized by this record.

### 6.2 Mac downtime — APPROVED BY LUCAS (26/12/2026)
**Decision:** Accept Mac downtime for the small closed beta, including sleep, power/network loss and maintenance.  
**Summary:** The Mac is not an always-on production host. PWA clients must retain durable local data and retry queued sync when the host returns. If dependable browser access at all times becomes necessary, move to a paid always-on host or later evaluate Cloudflare after its technical tests. This accepts the availability trade-off; it does not authorize any host configuration.

### 6.3 Off-device backups — APPROVED BY LUCAS (26/12/2026)
**Decision:** Daily encrypted backups stored off the Mac, plus periodic restore drills.  
**Summary:** A backup stored only on the Mac does not protect against Mac loss or disk failure. Destination, encryption/key ownership, retention and restore operator still need a concrete design before configuration. This approves the backup policy, not a storage provider, credentials, backup job or restore execution.

### 6.4 Beta data boundary — APPROVED BY LUCAS (26/12/2026)
**Decision:** Synthetic/non-personal data only until OQ-014 is approved. No real learner data may be entered or synchronized before that gate is explicitly cleared.  
**Summary:** A private beta is still processing personal data if real learner records are entered. Mac hosting and Tailscale do not remove privacy/legal obligations. This is an approved restriction, not a waiver of OQ-014.

### 6.5 JWT trust configuration and identity provider — PENDING
**Recommendation:** Choose one established identity provider only after checking its access-token contract; require exact issuer and audience validation against a pinned/trusted JWKS source.  
**Summary:** Lucas must supply the exact `iss`, `aud`, JWKS/issuer metadata URL, accepted algorithms and token type/profile. Do not guess these values or accept a token merely because its signature verifies. Account/invitation policy must also be defined.

### 6.6 Learner/account cardinality and invitations — PENDING
**Recommendation:** One authenticated principal maps to one learner for the first beta unless a concrete requirement justifies a separate account-to-learner membership model; invite testers explicitly and support revocation.  
**Summary:** Stable learner identity is required by V0-008, but account policy is not settled by DEC-003. The mapping affects authorization, sharing, recovery and data export. Do not hard-code an assumption into domain entities before this choice is confirmed.

### 6.7 Sync protocol and conflict UX — PENDING
**Recommendation:** Use the published protocol as the baseline: append-only evidence, per-record idempotency, base-version checks, explicit conflict responses and durable checkpoints. Approve any domain-specific exception before implementation.  
**Summary:** The transport contract is designed, but it has not yet passed owner review or acceptance tests. In particular, Lucas must approve how mutable conflicts are presented/resolved and what happens when an old client cannot safely synchronize. OQ-013 remains open until this is resolved.

### 6.8 Supported browsers and local durability — PENDING
**Recommendation:** Start with a deliberately narrow browser/device matrix and claim durable offline support only for combinations that pass persistence, restart, quota and recovery tests.  
**Summary:** Selecting own-sync removes PowerSync but does not waive durable client storage. The exact browser storage adapter/outbox and multi-tab behavior remain to be selected and tested. No silent in-memory fallback may be described as durable offline operation.

### 6.9 Backup retention, export, deletion and recovery policy — PENDING
**Recommendation:** Define a short documented beta retention policy, provide an owner-controlled export, and test full restore before any real learner data is considered.  
**Summary:** Daily backup alone does not decide how long backups remain, how deletion propagates into backups, or how a lost device/server is recovered. OQ-014 and data portability requirements still apply. Keep tombstones and mutation receipts consistent with the restored database.

### 6.10 Paid-host migration trigger and budget — PENDING
**Recommendation:** Keep the Mac for the bounded beta; move to a Brazil-region VPS when availability, memory, access friction or operational burden becomes unacceptable. Keep the HTTP protocol portable.  
**Summary:** Cloudflare Workers/D1 is a later option, not an automatic fallback. A VPS preserves the Node/Fastify + PostgreSQL shape with less migration work. Lucas must set the monthly ceiling and decide what event justifies paying for hosting.

### 6.11 Local Docker stack transition — PROPOSAL ONLY
**Recommendation:** After the own-sync API and its acceptance tests are ready, retire the PowerSync service from the beta Compose topology; retain PostgreSQL and repurpose the existing API placeholder for Fastify. Keep Caddy only if it remains useful as a local reverse proxy.  
**Summary:** The PowerSync container becomes unused under this decision, but no container should be removed or stopped now. Own-sync does not require PowerSync's logical-replication subscriber, PowerSync publication/slot or bucket-storage database. Inventory the actual Compose dependencies, environment variables, mounts and PostgreSQL replication state first. The existing broad `powersync` publication and any slot are evaluation scaffolding: do not delete or alter them, and do not change `max_slot_wal_keep_size`, without a separately approved cleanup task. Pin ARM64-compatible images and measure the complete stack against the Mac's 8 GB shared memory budget before accepting it.

## 7. Implementation and operational boundaries

This decision authorizes architecture selection and design documentation only. It does not authorize:
- local file edits, package installation, Docker Compose changes, container start/stop/removal or database commands;
- creation of Tailscale accounts/invitations, DNS, firewall, router or network changes;
- identity-provider account creation, credentials, secrets or JWT configuration;
- backups, cloud accounts, hosting purchases, deployment or public exposure;
- real learner data, external learner-data flows, CI/GitHub Actions, PR or merge.

Any such work requires a separate, exact task and the relevant Lucas approval. The Mac's 8 GB RAM suitability and service resource use remain to be measured under a separately approved test plan.

## 8. Approval

Lucas explicitly selected **Mac host + application-owned sync API + PostgreSQL** for the private beta on 26/12/2026. Cloudflare/D1 remains a later option. This record captures that selection and its scope; it does not treat unconfirmed operational defaults as approved.
