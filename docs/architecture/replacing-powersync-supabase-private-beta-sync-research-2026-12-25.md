# Replacing PowerSync and Supabase for the private beta

**Date:** 2026-12-25  
**Scope:** Temporary private beta for the owner, girlfriend, and a few invited testers; synthetic/non-personal data only.  
**Status:** Research/design only. No accounts, installs, deployments, DNS, credentials, database changes, or infrastructure actions were performed.

## Executive recommendation

Replace both Supabase and PowerSync for this beta. The strongest match is:

**PWA + TanStack DB (IndexedDB persistence and durable offline mutation outbox) + an application-owned TypeScript API on Cloudflare Workers Free + Cloudflare D1.**

This has no published inactivity pause or trial-expiry timer. It has hard free quotas, not unlimited capacity. The Worker is the security boundary and can strictly validate the original JWT signature, algorithm, issuer, audience, expiry, and other required claims before any database access. D1 is persistent storage; its internal compute scales to zero for billing, but that is not a project pause or database-expiration policy.

The tradeoff is significant: this is not a drop-in sync product. We must implement and test a small sync protocol, authorization-scoped data access, idempotency, and conflict policy. For a handful of beta users and a bounded app data model, this is manageable and avoids running a persistent server.

**Best alternative if minimizing sync-protocol implementation matters more than avoiding server operations:** PouchDB + Apache CouchDB on a self-managed VM, with a strict JWT-validating gateway in front of CouchDB. It has mature bidirectional replication and offline support, but CouchDB's documented JWT handler does not establish issuer/audience checks, and genuinely always-on free VM hosting remains the difficult part.

**Do not choose Electric or self-hosted PowerSync solely to solve the current problem.** Both still need a continuously available PostgreSQL source and persistent sync service. Electric has a clean auth-proxy pattern, but is read-path sync and requires an API for writes. Self-hosted PowerSync retains the existing issuer-validation concern unless every sync request is forced through a trusted gateway that validates the original token.

## Interpreting “never pause or expire”

I treated inactivity-based suspension and trial expiry as hard filters. No vendor can guarantee that a free plan will exist forever or that service will never be interrupted; free services remain subject to account standing, terms, quota changes, and provider outages.

- **Pass, with quota caveats:** Cloudflare Workers + D1. Current official docs publish free quotas and scale-to-zero billing, but no inactivity deactivation or trial expiration for these services.
- **Conditional / not a hard pass:** Google Cloud's Always Free Compute Engine e2-micro has no stated trial end date and is non-preemptible, but is US-region-only, very small, requires a billing account, and the free allowance can change.
- **Fail for strict no-idle-reclamation:** OCI Always Free A1. Its resources are lifetime-free within the account's home region, but Oracle explicitly reserves the right to reclaim instances that meet its 7-day idle criteria. Low beta traffic may trigger this.
- **Exclude:** Supabase Free (known 7-day inactivity pause) and PowerSync Cloud Free (one-week inactivity deactivation).

## 1. Recommended: application-owned sync API on Cloudflare Workers + D1

### Free duration, limits, and idle behavior

Current published Workers Free limits:
- $0 plan; 100,000 Worker requests/day across the account.
- 10 ms CPU time per invocation; 128 MB memory.
- 50 subrequests per invocation.
- Requests over the daily limit fail; this is not unlimited overflow capacity.

Current D1 Free limits:
- 10 databases per account.
- 500 MB maximum per database; 5 GB total account storage.
- 5 million rows read/day and 100,000 rows written/day.
- 7 days of Time Travel recovery on Free.
- D1 bills by usage and scales compute to zero when idle. That is a billing/runtime characteristic, not a one-week inactivity pause. The database persists when unused.

No trial countdown or inactivity deactivation is listed in current Workers/D1 free-plan documentation. The provider can still change the plan or suspend an account under its terms. An official source does not establish whether a payment card is required for every Brazilian account's Free signup; treat that as unverified.

### Offline-first and conflict behavior

D1 does not provide a client sync protocol. Pair it with a durable browser database:
- TanStack DB IndexedDB Collections persist rows across reloads and support local reads/writes while offline.
- TanStack's offline-transactions package provides a durable outbox and retries pending mutations when connectivity returns. The server must support idempotency keys.
- The app shell must also be cached as a PWA; local data persistence alone does not make the app launch offline.
- The application must define conflict behavior. Recommended baseline: each mutable record has a server version; a client mutation includes its base version and stable mutation ID. If the version is stale, return a conflict response with the current server version. Resolve by domain rule or explicit user choice; do not silently use last-write-wins for learning progress or authored content.

A minimal protocol:
1. GET /sync/pull?cursor=... returns authorized changes after a stable per-user cursor, plus the next cursor.
2. POST /sync/push submits a batch of mutations, each with a stable idempotency key and expected/base version.
3. The server validates the JWT and derives user identity from verified claims. It never trusts a client-supplied user/tenant ID as authority.
4. The server writes domain rows and append-only change events atomically. The client advances its cursor only after applying the complete response.
5. The client keeps unacknowledged writes in its durable outbox and retries safely after reconnect/reload.

For a small beta, poll on app start, foreground/resume, and a modest interval while active. Real-time WebSockets are unnecessary initially.

### Strict JWT issuer and audience validation

This is the strongest option for the issuer requirement because the application API owns the authentication boundary. A Cloudflare Worker can use a maintained JOSE/JWT library with a trusted JWKS endpoint and explicitly require:
- approved signing algorithm(s);
- exact expected issuer;
- exact expected audience, including correct handling of string vs array audience;
- valid signature and key ID;
- expiry, and not-before when present/required;
- required subject;
- application authorization and account membership checks.

Cloudflare's own Workers documentation demonstrates jose jwtVerify with explicit issuer, audience, and algorithm constraints. This is an implementation capability, not proof that our code is correct: add negative tests for wrong issuer, wrong audience, expired token, wrong algorithm, unknown key, missing subject, and cross-user record access.

Do not expose D1 directly to clients. Every protected read/write must go through the Worker. D1 has no PostgreSQL-style RLS boundary to rescue a missed authorization predicate; user/tenant filtering must be enforced in server code and tested.

### Region and latency for Recife

Workers execute on Cloudflare's global network. D1's primary placement is not available in South America according to the current location-hint list: supported hints are North America, Europe, Asia-Pacific, and Oceania. The database is created near the request origin by default, but no South American placement is offered. Read replicas can improve read locality, but do not make writes local or remove primary-region latency.

This is the main geographic drawback. Measure real write and sync round trips from Recife during a small proof of concept. The beta's low data volume may make latency acceptable, but this is not a Brazil-region database.

### Lock-in, effort, migration, and risks

- **Lock-in:** Moderate. Worker APIs are standard HTTP/JSON and D1 uses SQLite SQL, but D1 bindings, migrations, and deployment are Cloudflare-specific.
- **Build effort:** Medium-high. The durable local store/outbox is available, but the sync API, authorization, idempotency, cursor semantics, version checks, and conflict UX are application work. Treat this as a real feature, not a one-evening configuration task.
- **Migration:** Good if we keep a clean repository/service boundary and use portable SQL and explicit DTOs. Export D1 data, map SQLite schema to PostgreSQL, deploy the same HTTP API contract on a conventional Node host, and preserve client sync cursors/version semantics during cutover. Avoid D1-specific SQL features.
- **Risks:** daily quota exhaustion causes API failures; D1 primary outside South America increases write latency; a bug in the custom sync protocol can lose or duplicate changes; browser storage can be evicted or cleared; no database-level RLS; free-tier limits and terms can change. Maintain independent exports/backups and test restore.

## 2. RxDB replication primitives + our own API

RxDB is a client-side local-first database with an extensible replication engine. Its replication protocol supports pull/push handlers, checkpoints, deleted-document propagation, and conflict handling. It also provides a replication endpoint tester for a custom backend.

- **Free:** RxDB core is open-source; no trial expiry for the library. Check licensing for the exact package/version selected.
- **Host:** It does not provide a free always-on backend by itself. Pair it with the same Workers + D1 API, or a paid/self-hosted server.
- **Idle/pause:** Inherits backend behavior. With Workers + D1, no published inactivity pause; same quotas and regional caveat apply.
- **Offline:** Strong client-side local database and replication primitives; local writes can queue while offline and replicate after reconnect.
- **Conflicts:** The backend detects version/revision conflicts and returns current state; RxDB invokes the configured client conflict handler and can retry a resolved document. Its default conflict handler is not automatically the right business rule.
- **JWT:** The custom API validates issuer/audience. RxDB replication itself is not an authentication boundary.
- **Lock-in:** Low-to-moderate. RxDB's document model and replication semantics are client dependencies, but the HTTP endpoint can be replaced.
- **Effort:** Medium-high. Less protocol plumbing than starting from bare IndexedDB, but still requires a backend implementing and testing RxDB's replication contract, authorization, idempotency, and business conflict rules.
- **Migration:** Good if server storage stays behind an API and documents have stable IDs/version metadata. Map documents into PostgreSQL tables later.
- **Risks:** extra document-database abstraction in the client, bundle/runtime complexity, and conflict semantics still require deliberate design.

**Assessment:** Credible if RxDB's document model suits the app. For relational learning entities, TanStack DB + IndexedDB may be simpler; validate against the actual data model before deciding.

## 3. PouchDB + Apache CouchDB

This is the most mature batteries-included offline-first alternative considered.

- **Free:** PouchDB and Apache CouchDB are open-source software with no subscription or trial timer. Hosting is not free by itself.
- **Idle/pause:** CouchDB has no product-level inactivity pause. A VM host may still be reclaimed, stopped, or terminated.
- **Offline:** PouchDB uses IndexedDB in browsers. It can replicate bidirectionally with CouchDB, resume from checkpoints, and synchronize after connectivity returns.
- **Conflicts:** CouchDB retains conflicting revisions and deterministically selects a winner; the application can surface or resolve conflicts. It does not automatically merge arbitrary concurrent edits.
- **JWT:** CouchDB can verify signatures against configured trusted keys and require selected claims, but its documented JWT handler only validates claims explicitly listed in its required checks. The docs do not establish native exact issuer and audience validation. For the strict requirement, put a trusted gateway in front that verifies issuer/audience and authorization on every request, then uses CouchDB proxy authentication with a secret HMAC header. CouchDB must not be reachable directly from the public internet, or clients could bypass the gateway.
- **Lock-in:** Moderate-to-high if the application adopts CouchDB's document/revision model and replication protocol. PouchDB documents and CouchDB export are portable, but relational migration needs mapping.
- **Effort:** Medium for basic sync; medium-high once the auth gateway, per-user authorization, conflict UX, backup, and secure proxy configuration are included.
- **Migration:** Export documents and transform them into PostgreSQL tables. The HTTP app boundary can remain stable, but the underlying data model and replication protocol change.
- **Risks:** document model may be a poor fit for relational joins/reporting; gateway must protect every CouchDB endpoint including replication; conflict trees need UX/cleanup; self-hosting introduces patching and backup responsibility.

**Host caveat:** OCI A1 offers far more compute than this beta needs, but Oracle may reclaim idle instances when CPU p95, network, and (for A1) memory are all below 20% over a 7-day period. It fails a strict no-idle-reclamation requirement. Google Cloud's free e2-micro is non-preemptible and has no stated end date, but is limited to US regions, 1 GB RAM, 30 GB standard disk, and 1 GB monthly outbound transfer; it is a poor place to host a database + sync server for users in Brazil.

**Assessment:** Technically attractive sync, operationally unattractive under the no-pause/no-expiry/free-host constraints.

## 4. Electric Sync + PostgreSQL + application API

Electric is a real alternative sync engine, but it does not remove the need for a continuously available PostgreSQL source.

- **Free:** Electric Sync is open-source/self-hostable; no software subscription expiry for the self-hosted engine. Electric Cloud is a separate managed service and is not assumed free here.
- **Host:** Requires PostgreSQL with logical replication and a replication-capable role, plus a persistent Electric container and persistent filesystem for shape logs/metadata. No suitable free managed PostgreSQL option with guaranteed no-pause behavior was verified for this stack.
- **Idle/pause:** Self-hosted Electric has no inactivity pause, but its VM/database host may. It needs persistent disk and a long-running replication connection.
- **Offline:** Electric is a read-path sync engine for Postgres. It sends Shapes to clients over HTTP. Pair it with TanStack DB persistence/offline transactions for durable local state and queued writes.
- **Writes/conflicts:** Writes go through an application API, not Electric. The API owns authorization, validation, idempotency, concurrency, and conflict rules. Electric handles the read/sync path.
- **JWT:** Electric's documented auth pattern uses a gatekeeper and/or proxy. The proxy validates the JWT and shape scope; the gatekeeper can authorize access and mint a shape-scoped token. Put strict original issuer/audience validation in that proxy/gatekeeper. Do not expose Electric's HTTP API directly: Electric documents that default access is public.
- **Lock-in:** Moderate. PostgreSQL remains portable; Electric Shapes and its local integration are additional concepts, but the app can use its HTTP client/adapter boundary.
- **Effort:** Medium-high. Easier read replication than inventing a feed, but more components than Workers+D1: Postgres, Electric, auth proxy, API write path, persistent shape cache, and client persistence.
- **Migration:** Good at the data layer because Electric works with standard PostgreSQL schemas. Switching away from Electric later still requires replacing the read-sync protocol and client adapter.
- **Risks:** logical replication slot/WAL retention, persistent filesystem consistency, operational load, and a free host that can sleep/reclaim. It is not a drop-in replacement for PowerSync's complete read/write sync model.

**Assessment:** Reconsider if the project later moves to a paid PostgreSQL host and wants Postgres-native partial replication. Not the best free beta answer.

## 5. Keep PowerSync, but put strict authentication in front

PowerSync remains a technically capable offline-first sync layer, and self-hosting avoids PowerSync Cloud inactivity deactivation. However, it does not satisfy the issuer requirement by itself under the current C1-B finding.

A gateway could potentially validate the original token's issuer, audience, signature, expiry, and user authorization, then issue a short-lived internal token for PowerSync. This is only acceptable if:
- every client-facing PowerSync endpoint/transport is behind that gateway;
- direct access to PowerSync is blocked at the network layer;
- the gateway validates every request/connection and binds the token to the intended user and sync scope;
- internal tokens are short-lived and audience-restricted;
- negative tests prove that wrong issuer/audience tokens cannot reach sync data.

This is an architecture to prove, not an already-verified fix. It adds a security-critical proxy and retains PowerSync's service/SDK/hosting dependencies. It also needs a non-pausing PostgreSQL host and persistent PowerSync service. Do not weaken C1-B or assume that merely decoding a JWT in a proxy is validation.

## Comparison

| Option | Free duration / idle behavior | Offline + conflicts | Strict issuer/audience | Effort | Migration |
|---|---|---|---|---|---|
| Workers + D1 + TanStack DB | Free quotas; no published inactivity pause/expiry | IndexedDB + durable outbox; custom version/conflict policy | Yes, in API Worker | Medium-high | Good with HTTP boundary and portable schema |
| Workers + D1 + RxDB | Open-source client; same host limits/no pause | Replication primitives; custom conflict handler | Yes, in API Worker | Medium-high | Good; map documents to SQL |
| PouchDB + CouchDB | Software free; VM host caveat | Mature bidirectional sync; retained conflicts | Gateway required; native handler not enough | Medium-high | Moderate; document-to-relational transform |
| Electric + Postgres | Software free; no verified always-on free DB+host combination | Read sync; local persistence/outbox and write API needed | Proxy/gatekeeper required | High | Good DB portability; replace sync protocol |
| Self-hosted PowerSync | Software free; same VM/DB host caveat | Full offline sync model | Gateway-only workaround unproven here | Medium-high | Good DB portability; retain PowerSync-specific client/service |
| OCI-hosted CouchDB/Electric/PowerSync | A1 allowance lifetime of account, but idle VM can be reclaimed | Depends on engine | Depends on gateway | High ops | VM-to-paid-VPS straightforward |

## Why Cloudflare is the recommendation

It is the only evaluated candidate combining:
- a currently published $0 plan with no documented inactivity pause or trial-expiry timer;
- persistent data storage without a persistent VM process;
- a programmable server-side authentication boundary that can explicitly enforce issuer and audience;
- enough daily request and database quotas for a tiny beta, if the app stays small and usage is monitored;
- a standard HTTP API boundary that can move to Node + PostgreSQL later.

The downside is that D1 does not run in South America and the custom sync layer becomes our responsibility. Those are real costs. If latency or sync implementation effort is unacceptable, the honest fallback is a small paid VPS/managed PostgreSQL budget—not pretending an idle-reclaimable free VM is guaranteed always-on.

## Decisions and confirmations needed from Lucas

No action is authorized or required to publish this research. Before implementation, Lucas must decide:

1. **Hosting tradeoff:** accept Cloudflare D1's lack of a South America primary region in exchange for no published inactivity pause and no VM operations?
2. **Custom sync scope:** accept a small application-owned pull/push protocol, with version checks and conflict handling, instead of adopting a full sync server?
3. **Authentication provider:** confirm the exact expected JWT issuer and audience values and whether the API can validate against its JWKS endpoint. Do not put secret values in public repository docs.
4. **Beta data boundary:** confirm the beta remains synthetic/non-personal data only.
5. **Budget fallback:** if Cloudflare's latency/limits or implementation effort fail validation, is a small paid host within the previously stated R$5–15/month target acceptable, recognizing suitable managed services may exceed it?

## Suggested next step (research/design only)

Write a short sync-protocol design for the actual language-learning entities and test Cloudflare's regional latency/quota assumptions before implementing. No account or deployment action is needed for that design step.

## Primary sources

All limits and product behavior below were checked against current vendor/project documentation on 2026-12-25.

- Cloudflare Workers Free limits: https://developers.cloudflare.com/workers/platform/limits/
- Cloudflare Workers pricing: https://developers.cloudflare.com/workers/platform/pricing/
- Cloudflare D1 pricing: https://developers.cloudflare.com/d1/platform/pricing/
- Cloudflare D1 limits: https://developers.cloudflare.com/d1/platform/limits/
- Cloudflare D1 data location and location hints: https://developers.cloudflare.com/d1/configuration/data-location/
- Cloudflare Workers JWT verification example using JOSE issuer/audience options: https://developers.cloudflare.com/workers/configuration/federated-credentials/oidc-tokens/
- TanStack DB IndexedDB Collections: https://tanstack.com/db/latest/docs/collections/indexed-db-collection
- TanStack offline transactions: https://github.com/TanStack/db/blob/main/docs/guides/offline-transactions.md
- RxDB replication: https://rxdb.info/replication.html
- RxDB conflict handling: https://rxdb.info/transactions-conflicts-revisions.html
- PouchDB browser storage adapters: https://pouchdb.com/adapters.html
- PouchDB replication and conflict behavior: https://pouchdb.apache.org/guides/replication.html
- CouchDB JWT and proxy authentication: https://docs.couchdb.org/en/stable/api/server/authn.html
- Electric Sync overview: https://electric.ax/docs/sync/
- Electric authentication patterns: https://electric.ax/docs/sync/guides/auth
- Electric deployment and PostgreSQL requirements: https://electric.ax/docs/sync/guides/deployment
- OCI Always Free resources and idle-instance reclamation: https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm
- Google Cloud Free Tier e2-micro limits and regions: https://docs.cloud.google.com/free/docs/free-cloud-features
