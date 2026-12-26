# PowerSync + PostgreSQL vs application-owned sync on Cloudflare

**Plain-language summary for Lucas:** The MacBook M1 remains a viable no-VPS-cost host for a tiny private beta if everyone accepts downtime and testers use Tailscale. Keeping the existing Mac + PowerSync stack does **not** fix C1-B: PowerSync still lacks native issuer validation unless every client-facing path is protected by a proven API gateway.  
**A second Mac route is possible:** run an application-owned Node/Fastify sync API on the Mac with PostgreSQL. That API validates the original JWT's issuer and audience; the same pull/push protocol can later move to Cloudflare Workers/D1 or a VPS. This is custom sync work, not PowerSync.  
**Recommendation across the three:** prefer Mac + own-sync API for the smallest zero-hosting-cost beta if downtime is acceptable and the protocol is designed to be portable; choose Cloudflare if Brazil write latency passes and host-independent availability matters; choose Mac + PowerSync only after the issuer gateway is proven.  
**Decision update (26/12/2026):** Lucas approved Mac + application-owned sync API + PostgreSQL for the private beta in [LLP-DEC-018](../decisions/LLP-DEC-018-mac-hosted-application-owned-sync-private-beta.md). Cloudflare/D1 remains a later option. Tailscale access, downtime, daily off-device backups and synthetic-only data are still pending owner confirmation.

**Date checked:** 26/12/2026  
**Branch:** `design/v0-plan-revision-2`  
**Status:** Historical comparison and recommendation; the private-beta architecture choice is now recorded in LLP-DEC-018. No accounts, installations, deployments, DNS, credentials, database changes, infrastructure actions, or execution were performed.  
**Scope:** Compare PowerSync + PostgreSQL (hosted and self-hosted) with application-owned sync on Cloudflare Workers + D1, using the best-fitting client persistence/sync library found. Private beta only; synthetic/non-personal data remains the assumed boundary.

## 1. Executive recommendation

For a tiny private beta, the best choice depends on whether Lucas accepts host downtime. Mac + own-sync is the lowest-cost temporary host; Cloudflare is better when host-independent availability matters, subject to Brazil latency tests:

**React/TypeScript PWA → TanStack DB → browser OPFS-backed SQLite persistence + durable offline mutation outbox → TypeScript Worker API → D1.**

Use TanStack DB's browser SQLite persistence package (OPFS-backed through its browser SQLite adapter) for durable local collection data, and `@tanstack/offline-transactions` for the durable pending-mutation outbox. These are separate persistence responsibilities. The app shell still needs service-worker caching for offline startup. The API must implement an explicit pull/push contract, idempotency, per-user authorization, version checks, and domain-specific conflict handling.

Why this is the best current fit:
- It can preserve the project's approved OPFS/SQLite durability direction without paying for RxDB's premium OPFS storage.
- TanStack DB is a typed reactive data/query layer that fits a relational learning domain better than making every domain concept a replicated document.
- The durable outbox persists pending writes and retries them; the server must accept stable idempotency keys.
- The Worker is the single authentication and authorization boundary. It can verify the original JWT's signature, allowed algorithm, exact issuer, exact audience, expiry and required claims before touching D1.
- Workers Free + D1 Free have published quotas but no documented inactivity pause or project-expiry timer.

This is not a drop-in sync product. TanStack does not supply a complete PowerSync-like replication service. We must implement and test cursors, pull ordering, tombstones/deletions, replay, acknowledgements, conflict responses, schema evolution and recovery. This is meaningful work.

**PowerSync remains the better technical sync engine** if reducing sync implementation risk matters more than free hosting and the issuer requirement can be solved securely. It already supplies local database integration, queued writes, replication, checkpoints and catch-up. The application still owns backend validation and domain conflict rules. The obstacle is the current hosting/authentication combination, not that PowerSync is a poor sync engine.

## 2. The two complete architectures

### A. PowerSync + PostgreSQL

There are two materially different deployment paths:

1. **PowerSync Cloud + hosted PostgreSQL.** PowerSync operates the sync service; a PostgreSQL provider operates the source database. PowerSync Cloud Free is $0 but deactivates projects after one week of inactivity. Pro starts at $49/month and removes this deactivation. PostgreSQL hosting is an additional cost or has its own pause/compute constraints.
2. **Self-hosted PowerSync Open Edition + PostgreSQL.** The PowerSync Service is Apache-2.0 Open Edition software and has no software subscription charge. We operate the service and its bucket-storage database, plus the source PostgreSQL database, API, TLS, backups and monitoring. No product-level inactivity pause exists, but the VM/host can still stop, be reclaimed or fail.

PowerSync needs a PostgreSQL source with logical replication enabled, a replication-capable database role, a publication and a logical replication slot. The PowerSync Service also needs a bucket-storage database (PostgreSQL or MongoDB); it is separate from the source database's role in the architecture, although both databases could potentially be hosted by one PostgreSQL server if resources and isolation are adequate.

The application's API remains responsible for accepted writes, identity binding, authorization, domain validation, idempotency and domain conflict policy. PowerSync is not a substitute for those controls.

### B. Application-owned sync on Cloudflare

**React/TypeScript PWA → TanStack DB local store/outbox → Worker API → D1.**

- Worker runs globally and handles HTTPS API requests. It is not a persistent Node/Fastify process.
- D1 is the authoritative server-side relational store. Clients never connect directly to D1.
- The Worker validates JWTs and performs every protected read/write.
- The API writes domain rows and sync-feed events atomically using D1's transactional batch API.
- Client synchronization is HTTP pull/push. For this small beta, reconnect/app-resume polling is preferable to adding WebSockets.
- D1 is SQLite-based, not PostgreSQL. Keep SQL and schema usage portable to reduce later migration effort.

## 3. Criteria comparison

| Criterion | PowerSync + PostgreSQL | Workers + D1 + TanStack DB |
|---|---|---|
| **Cost** | PowerSync Open Edition software is free, but source PG + bucket storage + PowerSync service + API need hosting. PowerSync Cloud Free is $0 but deactivates; Pro starts at $49/month before PostgreSQL. | Workers Free + D1 Free + TanStack packages can be $0 within quotas. No persistent VM or managed sync subscription. |
| **Inactivity / pause risk** | Cloud Free: explicit one-week inactivity deactivation. Cloud Pro: no deactivation. Self-hosted: no PowerSync pause, but host/VM/database uptime and reclamation are our responsibility. | No inactivity pause or trial expiry is published for Workers/D1. D1 compute scales to zero for billing, while stored data persists. Quotas, account standing and provider policy still apply. |
| **JWT issuer enforcement** | Current self-hosted config documents JWKS/signature verification and an `audience` allow-list, but no `issuer` setting. The existing C1-B tests found no native issuer validation in PowerSync 1.32.2 / 1.32.4. A trusted gateway may validate the original JWT and issue a short-lived internal PowerSync token, but this end-to-end topology is not yet proven. | Worker code can explicitly require exact `iss`, `aud`, allowed algorithms, signature/JWKS key, `exp`, `nbf` (as required), `sub`, and application membership/authorization. This directly addresses C1-B, provided negative tests prove it. |
| **Audience enforcement** | Native configuration explicitly supports an audience allow-list. It does not imply issuer validation. | Explicitly validated by the same Worker JWT verification step. |
| **Offline correctness** | Strongest out of the box: PowerSync client SDK + local SQLite + queued writes, replication/checkpoints and catch-up. Still must pass the approved browser/device durability matrix and test rejected writes, account switching and convergence. | TanStack DB can persist collections in browser OPFS-backed SQLite; offline-transactions provides a durable outbox with retry. We must implement the replication protocol and ensure cursor advancement only after durable application of a complete pull response. Browser storage can still be evicted or cleared. |
| **Conflict handling** | PowerSync does not decide the learning-domain conflict policy. Backend write endpoint remains authoritative. Version checks, evidence immutability and explicit domain resolution are still required. | Fully application-owned. Use stable mutation IDs, expected/base versions, server versions and explicit conflict responses. Never silently use last-write-wins for learner evidence, progress or authored content. |
| **Implementation effort** | Lower sync-engineering effort; higher deployment/operations and gateway proof effort. | Medium-high to high. Client persistence/outbox reduce some work, but we own pull/push, cursors, authorization, idempotency, conflict behavior, deletion propagation, schema evolution and recovery. |
| **Latency from Brazil** | Best if source PG, PowerSync and API are hosted in São Paulo/GRU. PowerSync Cloud region must be verified for the project. Managed PostgreSQL region and service-to-service path matter. | D1 primary cannot currently be placed in South America. Read replicas are global but read-only; writes still go to the primary. Expect a potentially noticeable write/sync round trip from Recife and measure it before accepting. |
| **Security boundary** | PostgreSQL RLS is not a complete safety net for PowerSync replication: its source role needs broad read/replication privileges, and sync streams must correctly scope client data. Gateway must protect every client-facing PowerSync endpoint if it is part of the issuer solution. | Worker is the only path to D1. D1 has no PostgreSQL RLS; every query must enforce ownership/tenant scope in code. Fewer exposed services, but a missed predicate or broken JWT check is serious. |
| **Testability** | Strong sync tooling and local test setup; existing LLP-DEC-013 defines a bounded acceptance suite. Gateway and issuer behavior need separate integration/security tests. | Worker handlers, D1 transactions and client protocol can be tested directly. We need our own failure/replay/convergence matrix; TanStack outbox tests do not prove our server protocol is correct. |
| **Migration to paid hosting** | Natural: move self-hosted containers and PostgreSQL to a paid VPS/managed PostgreSQL, or move PowerSync Cloud to a paid tier. Keep the app's PowerSync adapter. | Move Worker HTTP API to Node/Fastify and D1 data to PostgreSQL. Preserve the HTTP sync contract and client cursor/version semantics; replace the D1 repository adapter. |
| **Migration to PostgreSQL** | Already PostgreSQL. Standard PostgreSQL backup/restore and schema migrations; provider-specific extensions and replication settings still need review. | D1 is SQLite. Export and transform schema/data to PostgreSQL. Keep portable SQL, stable IDs, explicit timestamps/versions, and avoid SQLite-only behavior. The API boundary makes this manageable, not automatic. |
| **Operational burden** | High when self-hosted: patching, TLS, firewall, secrets, backups, WAL/slot monitoring, PowerSync compaction and service health. Lower with PowerSync Cloud, but Cloud Free pause and Pro cost remain. | Low infrastructure operations. We own API correctness, D1 backup/export/restore, quota monitoring, Worker deployment and Cloudflare account controls. |
| **Lock-in** | PostgreSQL is portable; PowerSync SDK, Sync Streams, bucket storage and token integration are service-specific. | HTTP contract is portable; D1 SQL/bindings and TanStack collection adapters are replaceable. SQLite-to-Postgres data migration is the main data portability cost. |

## MacBook M1 + Tailscale as a third candidate

The earlier 8bdd944 assessment remains valid: an M1 MacBook with 8 GB unified memory can plausibly host a tiny private beta, but it is not an always-on server. The ARM64 image families for PostgreSQL, PowerSync Service, Caddy and Node were assessed as supported; verify the exact pinned image manifest/digest before using it. Memory is tight because macOS and Docker Desktop's Linux VM share the same 8 GB. A small-load memory test and backup/restore drill are required before relying on it.

Use Tailscale private access (e.g. Serve) rather than opening router ports or exposing PostgreSQL/PowerSync directly. Every tester must be able to install Tailscale and be invited to the tailnet. Tailscale controls reachability; it does not replace application JWT validation or per-user authorization. The service will be unavailable when the Mac sleeps, loses power/network, restarts or is maintained. Clients must keep durable local data and retry sync when the Mac returns.

### Mac candidate A: keep the existing PowerSync + PostgreSQL stack

This is operationally plausible and preserves PowerSync's local SQLite, upload queue, replication and checkpoints. **It does not solve the issuer blocker.** The PowerSync issuer-validation limitation is independent of CPU architecture and hosting location. C1-B remains blocked unless a trusted API gateway validates the original token's signature, exact issuer, audience, expiry and required claims, then issues a short-lived internal token—and every client-facing route is forced through that gateway with no bypass. This gateway design is not yet proven. The Mac is not a reason to weaken strict authentication.

### Mac candidate B: replace PowerSync with an application-owned API on the Mac

This is a viable alternative: run the existing Node/Fastify API and PostgreSQL on the Mac, with no PowerSync Service or bucket-storage database. The API validates the original JWT (signature/JWKS, algorithm allow-list, exact issuer, exact audience, expiry, subject and authorization) on every protected request. The PWA uses a durable local store and outbox, such as TanStack DB with OPFS/SQLite persistence plus offline-transactions. The API implements the same pull/push protocol, cursors, idempotency, change feed, tombstones and domain-specific conflicts described for Cloudflare.

This avoids the PowerSync issuer blocker because PowerSync is no longer in the request path. It does **not** avoid custom sync engineering: the application owns the protocol and must test replay, partial failures, convergence, account isolation, schema evolution and recovery. It is likely lighter than the full PowerSync stack because it removes the PowerSync service and bucket store, but 8 GB memory suitability is unmeasured.

Keep the protocol and domain rules independent of Fastify and database-specific SQL: stable HTTP endpoints, versioned cursors, stable mutation IDs, base versions, append-only change events and explicit conflict responses. This makes the API portable to a paid VPS with Node/Fastify + PostgreSQL. Moving it to Cloudflare later requires adapting Fastify handlers to Workers and the PostgreSQL repository/schema to D1/SQLite; the protocol and domain rules can remain the same. It is not a zero-effort host migration.

### Three-way comparison for the Mac candidate

| Criterion | Mac + existing PowerSync/PostgreSQL | Mac + own-sync API/PostgreSQL |
|---|---|---|
| Cost / pause | No VPS bill; no provider inactivity pause, but Mac sleep/power/network causes downtime. | Same host cost and downtime; fewer services may reduce resource pressure. |
| Issuer / audience | Still hits C1-B unless a mandatory gateway validates issuer and audience and blocks bypass. | Fastify validates issuer and audience directly; no PowerSync issuer limitation. |
| Offline correctness | PowerSync supplies local SQLite, queued writes and replication; existing browser/device acceptance gate still applies. | Durable local store/outbox plus custom pull/push; client stays usable during Mac downtime but sync waits. |
| Conflict handling | Backend still owns domain validation and conflict policy. | Entire sync conflict protocol is application-owned; no blind last-write-wins for learning evidence. |
| Implementation effort | Less sync code, but gateway proof and PowerSync acceptance remain. | More engineering/testing for sync; conventional Node/PostgreSQL deployment is straightforward. |
| Brazil latency | Potentially good local path, limited by home upload/network and Tailscale routing. | Same local-network advantage; test from each tester's actual network. |
| Security / testability | Private Tailscale access is not auth; gateway bypass and cross-user isolation need negative tests. | One API security boundary; test JWT failures, cross-user access, replay, idempotency and recovery. |
| Migration | Move Compose services and PostgreSQL to a Linux VPS; preserve PowerSync adapter. | Move Node/Fastify + PostgreSQL to VPS by backup/restore; or adapt the same HTTP protocol to Workers/D1. |
| Operational burden | Mac, Docker, PostgreSQL, PowerSync, bucket storage, gateway, backups and Tailscale. | Mac, Docker, PostgreSQL, API, backups and Tailscale; less infrastructure, more application responsibility. |

**Mac recommendation:** if Lucas accepts downtime and private Tailscale-only access, Mac + own-sync API is the strongest temporary beta option: no VPS cost, strict JWT checks live in the application API, and the protocol can later move to a VPS or be adapted to Cloudflare. Choose Mac + PowerSync only if the issuer gateway is proven end-to-end. If the beta must be available while the Mac sleeps, use Cloudflare after the latency/CPU/durability tests or pay for a reliable host.

## 4. Cost and pause details

### PowerSync Cloud

Current published plan details:
- **Free:** $0/month; up to 2 GB synced/month, 500 MB hosted on PowerSync Service, 50 peak concurrent clients, two service instances and one source database connection per instance. Projects are deactivated after one week of inactivity.
- **Pro:** from $49/month; no project deactivation, 30 GB synced/month and 10 GB hosted included. Additional usage/instances can cost more.
- **Team:** from $599/month; not relevant to this beta's budget.

PowerSync Cloud Free is therefore not compatible with a strict “must not pause because the beta is quiet” requirement. Pro fixes that particular pause policy, but the starting price alone exceeds the previously stated R$5–15/month target before paying for PostgreSQL.

### Hosted PostgreSQL with PowerSync

- **Supabase Free:** 500 MB database and free project pausing after a week of low activity. It offers São Paulo placement, but the pause policy conflicts with the requirement. Paid Pro removes automatic inactivity pausing but costs materially more than the target budget; backups/egress and other costs still need checking.
- **Neon Free:** 1 GB storage and 100 CU-hours/month; compute scales to zero after five minutes. A continuously connected logical replication subscriber prevents scale-to-zero. At the 0.25 CU minimum, 100 CU-hours is only 400 hours (about 16.7 days in a 30-day month), before considering transfer. This is not a viable always-on PowerSync source on Free.
- **Aiven Free:** small single-node allowance (previously researched as 1 CPU, 1 GB RAM, 1 GB disk and 20 connections), with inactivity power-off behavior. The exact Free-tier permission/compatibility for PowerSync's replication role, publication and slot must be proven; it is not a dependable no-pause answer.
- **Fly.io Managed Postgres Developer:** the prior V0-029 assessment found a low-cost São Paulo option, but the Developer database pauses when idle and its smallest tier is constrained. A continuous replication connection may keep it active, but then compute is continuously consumed and billed. Do not assume it is free.
- **Paid Brazil-region VPS:** V0-029's indicative Vultr GRU figures were about $15/month for 1 vCPU/2 GB and about $30/month for 2 vCPU/4 GB. These were research estimates, not a quote; a full PostgreSQL + PowerSync + API stack needs resource testing. This is above the stated R$5–15/month budget at typical exchange rates.

### Self-hosted PowerSync

The Open Edition Service is Apache-2.0 and has no license fee. That does not make the whole architecture free. It requires:
- A continuously running host for PostgreSQL source, PowerSync Service, bucket-storage DB and API/reverse proxy.
- Persistent disk and backups, including off-host copies and tested restores.
- TLS, firewall, secrets, patching, monitoring and disk/WAL alerts.
- Recovery procedures for a lost bucket store (PowerSync documents that the service can re-replicate from the source, but clients may need to download their data again).

A free VM is not automatically reliable: OCI A1 has an idle-reclamation policy, and low-traffic beta usage can meet its criteria. A laptop/Mac-hosted setup avoids a monthly VM bill but transfers availability, home-network exposure, power, sleep, backup and administration risks to the owner. It is suitable for a controlled experiment, not an assumed dependable public service.

### Cloudflare Workers + D1

Current published Free limits:
- Workers: 100,000 requests/day/account, 10 ms CPU per request, 128 MB memory and 50 subrequests/request.
- D1: 10 databases/account, 500 MB per database, 5 GB total account storage, 5 million rows read/day, 100,000 rows written/day and 7 days of Time Travel recovery.
- D1 usage-based compute scales to zero when idle; this is not an inactivity pause or database expiry policy.
- Requests or database operations beyond free quotas can fail or require an upgrade. The free plan is not an availability guarantee.

The 10 ms CPU limit deserves a real test: cryptographic JWT validation, payload validation and sync batching must remain within it. Network waiting time does not count as Worker CPU time, but application CPU does.

## 5. Client-store assessment: TanStack DB vs RxDB

### Recommended for this project: TanStack DB + browser OPFS SQLite + offline-transactions

The initial replacement research proposed TanStack DB IndexedDB Collections. This deeper comparison found a better variant for the approved durability direction: TanStack's browser SQLite persistence adapter uses OPFS-backed SQLite, while `@tanstack/offline-transactions` provides a separate durable mutation outbox. This keeps a relational/reactive client data model and avoids requiring RxDB's paid OPFS storage.

Important boundaries:
- Collection persistence and pending-mutation persistence are separate. Test both across reload, browser restart, quota failure and abrupt termination.
- The offline executor uses a leader tab for durable outbox processing; non-leader tabs use the online-only path. Multi-tab behavior must be tested.
- The backend must support repeated idempotency keys because a mutation may be retried.
- TanStack DB does not replace the server sync protocol or business conflict rules.

### RxDB: stronger built-in replication, but a storage/license tradeoff

RxDB has a more complete client replication engine: pull/push handlers, checkpoints, deleted-document propagation, conflict handlers and an endpoint tester for custom backends. Its core is Apache-2.0 and free. However, the free browser storage path uses Dexie (IndexedDB); RxDB lists its OPFS and dedicated IndexedDB storage plugins under Pro, currently $99/month billed annually. The free core is attractive if we accept Dexie/IndexedDB instead of the approved OPFS-backed SQLite direction. It is not my first recommendation under the current zero-cost constraint.

If Lucas prioritizes built-in replication correctness over retaining OPFS/SQLite, RxDB + Workers/D1 is a credible alternative and should be tested rather than dismissed. It still needs an authenticated API and domain-specific conflict rules.

## 6. Sync correctness and security design requirements

Whichever architecture is chosen, these are mandatory:

1. **Identity:** derive the user/principal only from verified token claims. Never trust a client-supplied user or tenant ID.
2. **JWT:** validate signature against trusted JWKS, an explicit algorithm allow-list, exact issuer, exact audience, expiry, not-before where applicable, key ID and required subject. Reject malformed, missing and unexpected claims.
3. **Authorization:** enforce per-user/account scope on every read, write, pull and subscription. Add cross-user negative tests.
4. **Idempotency:** every mutation has a stable client-generated ID. The server records its outcome so a retry cannot apply the same mutation twice.
5. **Atomicity:** domain state and its change-feed/outbox event commit together. On D1 use a transactional `batch()`; on PostgreSQL use a database transaction.
6. **Cursor correctness:** order changes by a stable monotonic sequence plus unique tie-breaker. A client advances its cursor only after applying the entire response successfully. Reconnect must safely replay.
7. **Deletes:** represent deletions as replicated tombstones/events long enough for offline clients to observe them; do not make a hard delete invisible to a stale client.
8. **Conflicts:** compare the submitted base version with the server version. Return the current server state on stale writes. Resolve by domain-specific rule or explicit user choice; do not use generic last-write-wins for evidence, progress or authored learning content.
9. **Evidence integrity:** observations remain append-only; corrections/invalidation create superseding records. Sync must not silently rewrite or discard learner evidence.
10. **Schema evolution:** version payloads and migrations. An old offline client must receive a deliberate compatibility response, not corrupt current state.
11. **Browser durability:** cache the PWA shell; test OPFS and outbox durability separately on supported browsers. Browser storage can be evicted, cleared or unavailable. No silent memory fallback may count as durable offline support.
12. **Recovery:** test backup/export and restore. For PostgreSQL logical replication, monitor slot lag and WAL retention. A slot can retain unbounded WAL when `max_slot_wal_keep_size = -1`; a configured cap can instead cause a lagging slot to lose required WAL and need reinitialization. No WAL setting change is authorized by this comparison.

## 7. Recommendation and decision gates

### Recommendation

**Prefer Mac + application-owned Node/Fastify sync API + PostgreSQL for the first tiny beta if Lucas explicitly accepts downtime and Tailscale-only access.** This avoids monthly hosting cost and the PowerSync issuer blocker while preserving a portable HTTP sync protocol. If host downtime is unacceptable, prefer Cloudflare Workers + D1 + TanStack DB only after Brazil latency, Worker CPU and browser durability tests pass. Mac + existing PowerSync is third choice until its issuer-validating gateway is proven.

Reasons:
- It best satisfies the hard no-inactivity-pause and zero-hosting-cost constraints currently under consideration.
- It gives us direct, testable issuer and audience validation without depending on PowerSync's current JWT claim support.
- It removes the need to keep PostgreSQL logical replication, a PowerSync service and bucket storage continuously running.
- The PWA, React/TypeScript client and domain/application boundaries can remain.
- A stable HTTP sync API allows a later move from Workers/D1 to Node/Fastify/PostgreSQL without making Cloudflare the domain model.

Conditions before implementation:
- Measure D1 write and pull round-trip latency from Recife; D1 has no South America primary location hint. Read replicas improve some reads but do not localize writes.
- Prove Worker JWT verification and sync handlers stay within the 10 ms CPU limit under realistic payloads.
- Test OPFS collection persistence and the durable outbox independently in the intended browser matrix, including Safari/iOS and quota/eviction behavior.
- Write the protocol and failure matrix before coding; use append-only change events, idempotency, version checks and explicit conflicts.
- Keep synthetic/non-personal data only until OQ-014 is resolved and approved.

**If Mac downtime becomes unacceptable:** move the own-sync API and PostgreSQL to a paid Brazil-region VPS (same protocol and conventional runtime), or adapt the API to Workers and data to D1 after measuring latency. If Lucas prefers PowerSync, self-host it with PostgreSQL on a paid Brazil-region host only after a mandatory issuer-validating gateway is proven. Do not select PowerSync Cloud Free for a beta that must not deactivate after inactivity; do not weaken issuer validation.

## 8. Approved decisions affected

This comparison does not itself amend any decision.

| Existing record | If Cloudflare own-sync is chosen | If PowerSync is kept | If Mac hosts the beta |
|---|---|---|---|
| **LLP-DEC-003 — local-first synchronization** | Keep. Local-first plus backend sync remains. | Keep. | Keep. Local-first plus backend sync remains. |
| **LLP-DEC-010 — web-first PWA** | Keep. React/TypeScript/Vite PWA remains. | Keep. | Keep. React/TypeScript/Vite PWA remains. |
| **LLP-DEC-011 — technology foundation** | Must be formally revised: replace PowerSync/OPFS SDK sync with TanStack DB + OPFS SQLite/outbox; replace Node/Fastify + PostgreSQL backend with Worker API + D1. React/TypeScript/Vite remains. | Keep the selection, but record the authentication gateway and hosting choice as unresolved conditions. | Mac + PowerSync retains the selected stack but needs gateway/hosting conditions. Mac + own-sync formally replaces PowerSync with application-owned sync while retaining Node/Fastify + PostgreSQL; Mac is temporary hosting. |
| **LLP-DEC-012 — architecture contracts/boundaries** | Keep domain/application independence and adapter boundaries; update infrastructure adapters and add explicit sync protocol contracts. | Keep; add gateway and PowerSync deployment/auth contracts. | Keep domain/application independence; update sync adapter/contracts for own-sync or add gateway contracts for PowerSync. |
| **LLP-DEC-013 — PowerSync acceptance authorization** | Do not treat it as authorization for Cloudflare work. If Cloudflare is selected, formally close/supersede the PowerSync-specific evaluation gate and define a separate acceptance plan for Worker/D1/TanStack. | Remains applicable. Its authorization is bounded to local synthetic evaluation; local install/execution still requires a separate exact runner task. | Mac + PowerSync remains subject to the PowerSync gate and issuer gateway proof. Mac + own-sync requires Lucas to supersede/close the PowerSync-specific gate and approve a new own-sync acceptance plan. |
| **V0-029 — hosting assessment** | Reopen/supersede the PowerSync/Node/Postgres shortlist for the beta backend; assess Cloudflare account/region/quotas and data-export controls. | Keep as the hosting baseline, but update with current PowerSync Cloud pause/cost and issuer-gateway findings. | Add MacBook M1 + Tailscale as temporary low-availability hosting, with a later VPS cutover path. |
| **OQ-013 — sync/auth/conflict contracts** | Resolve with the pull/push protocol, JWT rules, cursor, idempotency, conflict, recovery and migration decisions. | Resolve with PowerSync Sync Streams, gateway/token exchange, write endpoint, replication and WAL operations. | Own-sync: resolve the same pull/push contract against Node/PostgreSQL. PowerSync: resolve gateway, token exchange, write endpoint, replication and WAL operations. |
| **OQ-014 — privacy/legal gate** | Remains a hard gate before any personal learner data is stored or synchronized. | Same. | Same; Mac/Tailscale does not waive the privacy/legal gate. |

## 9. Exactly which decisions Lucas must make

No implementation is authorized until Lucas explicitly decides:

1. **Sync architecture and initial host:** keep PowerSync + PostgreSQL, or replace it with application-owned sync? If replacing it, choose Mac + Node/Fastify + PostgreSQL or Cloudflare Workers + D1. My recommendation is Mac own-sync if downtime is acceptable; Cloudflare if it is not and latency passes.
2. **Local durability tradeoff:** if choosing Cloudflare, accept TanStack's browser OPFS/SQLite persistence plus separate durable outbox as the replacement for PowerSync's local SQLite/sync engine? The browser matrix must pass; no silent fallback.
3. **Downtime and access:** accept the Mac being offline during sleep, power/network failure and maintenance, and require every tester to use Tailscale? Or require browser-only access independent of the Mac? If the latter, choose Cloudflare after latency tests or a paid Brazil-region host.
4. **Authentication contract:** confirm the exact expected JWT issuer, audience and JWKS endpoint (do not publish secrets). If choosing PowerSync, explicitly accept a gateway-based issuer-validation design only after it proves that no client can bypass the gateway; otherwise PowerSync remains blocked by C1-B.
5. **Budget and migration:** confirm whether R$5–15/month remains a strict ceiling and when a paid Brazil VPS is acceptable. For Mac own-sync, approve a portable HTTP protocol and PostgreSQL backup/restore path; for Cloudflare, accept D1-to-PostgreSQL migration work; for PowerSync, accept host operations and gateway proof.
6. **Beta data boundary:** reconfirm synthetic/non-personal data only until OQ-014 is separately resolved and approved.

These are the complete owner decisions needed to select the architecture and authorize its next design/acceptance work. A selection does not authorize account creation, installation, local execution, deployment, spending, DNS/firewall changes, real learner data or CI.

## 10. Sources checked

### PowerSync
- Pricing, Free inactivity deactivation and Pro starting price: https://powersync.com/pricing
- Open Edition and licensing: https://powersync.com/legal/licensing-terms
- Self-hosted configuration, JWKS and supported audience setting: https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- Authentication overview: https://docs.powersync.com/configuration/auth/overview
- Self-hosted deployment architecture and resource guidance: https://docs.powersync.com/maintenance-ops/self-hosting/deployment-architecture
- PostgreSQL source setup and logical replication: https://docs.powersync.com/configuration/source-db/setup
- PostgreSQL sync architecture: https://powersync.com/sync-postgres

### Cloudflare
- Workers Free limits: https://developers.cloudflare.com/workers/platform/limits/
- D1 Free limits and Time Travel: https://developers.cloudflare.com/d1/platform/limits/
- D1 pricing and scale-to-zero billing: https://developers.cloudflare.com/d1/platform/pricing/
- D1 data location and unsupported South America location hints: https://developers.cloudflare.com/d1/configuration/data-location/
- D1 read replicas and write-primary behavior: https://developers.cloudflare.com/d1/best-practices/read-replication/
- D1 transactional batch behavior: https://developers.cloudflare.com/d1/worker-api/d1-database/
- Worker database connectivity options: https://developers.cloudflare.com/workers/databases/connecting-to-databases/

### Client storage and replication
- TanStack DB browser SQLite persistence: https://tanstack.com/db/latest/docs/guides/sqlite-persistence
- TanStack DB IndexedDB Collections: https://tanstack.com/db/latest/docs/collections/indexed-db-collection
- TanStack offline transactions: https://github.com/TanStack/db/blob/main/docs/guides/offline-transactions.md
- RxDB replication checkpoints, conflicts and endpoint tester: https://rxdb.info/replication.html
- RxDB license and Free/Pro storage distinction: https://rxdb.info/premium/

### PostgreSQL and hosting
- PostgreSQL replication slot WAL retention / `max_slot_wal_keep_size`: https://www.postgresql.org/docs/current/runtime-config-replication.html
- Supabase Free project inactivity pausing: https://supabase.com/docs/guides/platform/free-project-pausing
- Neon logical replication and scale-to-zero: https://neon.com/docs/guides/logical-replication-guide and https://neon.com/docs/guides/scale-to-zero-guide
- Prior project hosting assessment (Fly.io/Vultr and cost estimates): https://github.com/lucasdeholanda/language-learning-platform/blob/design/v0-plan-revision-2/docs/architecture/hosting-options-assessment.md

Prices and quotas are provider-published snapshots, not guarantees. Confirm region availability, account eligibility, exact service tier and final charges before any account or hosting decision.
