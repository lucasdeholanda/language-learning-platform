# LLP-PHASEC-C1-DESIGN-001 — Synthetic Identity, JWKS, Evaluation API and PostgreSQL Publication

**Status:** Design proposal for Lucas's review. Planning only; execution is not authorized.  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Target branch:** `design/v0-plan-revision-2`  
**Scope:** C1 design only; no implementation, commands, database changes, container changes, installs, or service interaction.

## Summary for approval

Define the smallest disposable identity issuer and API needed to authenticate two fabricated learner principals for the local PowerSync evaluation.  
Specify JWT/JWKS behavior, a narrowly scoped synthetic write API, idempotent persistence, and the missing PostgreSQL publication.  
Preserve the existing Docker stack, persistent volumes, local `.env`, and loopback port 8201; do not change ports or expose services.  
This is a design/specification only: no code, SQL, key generation, endpoint calls, publication creation, or execution is authorized.

## 1. Purpose and authority

C1 supplies the identity and write-receiver prerequisites for C2's first authenticated PowerSync sync slice. It implements none of the product's authentication, API, learner, or evidence architecture.

This proposal is subordinate to:
- `handoff/LLP-POWERSYNC-LOCAL-002-PLAN.md`;
- `docs/architecture/powersync-acceptance-evaluation-plan.md`;
- the existing local scaffold and the live C0/C0-follow-up observations.

The owner approved drafting this specification, not implementing it. C1 execution requires Lucas to approve a separate exact runner task. C2 remains a separate approval gate after C1 has passed.

**Authority boundary:** this document authorizes no file edits, installs, package downloads, key generation, SQL, API requests beyond already completed C0, container lifecycle actions, configuration changes, PowerSync SDK use, `connect()`, Git operations by Claude, CI, PR, merge, or deployment.

## 2. Verified baseline and discrepancies

### 2.1 Current local facts supplied by the completed C0 inventory

- Four local containers were reported up.
- The Windows loopback route `http://api.localhost:8201/health` returned HTTP 200 through Caddy to the health-only placeholder API.
- The host-side proxy binding is `127.0.0.1:8201`; preserve it.
- The placeholder API implements only `GET /health`; it does not implement JWKS, token issuance, or write handling.
- PowerSync config currently references `http://api:3000/api/auth/jwks` and audience `powersync`.
- That JWKS endpoint is not implemented.
- PostgreSQL reports `wal_level=logical`, but the live inventory found no publications.
- Node and `psql` are not installed in WSL. This is an observation, not permission to install either.
- Existing local state, volumes, and ignored `infra/local/.env` must be preserved.

These observations take precedence over assumptions from repository initialization scripts or older documentation.

### 2.2 Repository configuration inspected

- `infra/local/compose.yaml` defines PostgreSQL, the health-only Node placeholder, PowerSync Service `journeyapps/powersync-service:1.32.2-next`, and Caddy. Only Caddy publishes a host port, bound to loopback.
- `infra/local/powersync/powersync.yaml` uses the PostgreSQL source/storage URIs, `client_auth.jwks_uri: http://api:3000/api/auth/jwks`, and audience `powersync`.
- `infra/local/powersync/sync-config.yaml` has a synthetic `local_test_records` stream filtered by `owner_id = auth.user_id()`.
- `infra/local/api/placeholder.mjs` is health-only and returns 501 for other routes.
- `infra/local/postgres/init/10-local-init.sh` describes a `powersync` publication `FOR ALL TABLES` during first-time database initialization. C0 found no publication in the already-existing database. PostgreSQL init scripts do not retroactively run against an initialized persistent data directory.
- `docs/operations/local-docker.md` describes the intended fixture publication, but its documentation is not evidence that the current database has it.

**Required reconciliation:** C1 must inspect the live publication catalog read-only before proposing the exact SQL execution task. Do not assume the initialization script ran successfully or re-run it. The proposed publication below is intentionally narrower than the script's `FOR ALL TABLES` declaration.

## 3. Design goals and non-goals

### Requirements

1. Use only fabricated principals and synthetic records.
2. Use an asymmetric signing key and short-lived JWTs.
3. Make the public verification key available through the configured in-network JWKS URI.
4. Ensure PowerSync and the evaluation API validate the same issuer, audience, signature, and expiry.
5. Derive principal identity from verified JWT claims, never from an untrusted request field.
6. Enforce principal ownership on every write.
7. Persist accepted source facts and idempotency outcomes atomically.
8. Keep the API private to the existing local Docker network and the existing loopback Caddy boundary.
9. Preserve existing volumes, database contents, local credentials, service images, and port 8201.
10. Keep evaluation implementation disposable and outside product code.

### Explicit non-goals

No real authentication provider, account lifecycle, registration, passwords, refresh tokens, user management, production session policy, product schema, product API, analytics, arbitrary SQL, real learner data, public/LAN endpoint, cloud resource, or production-readiness claim.

## 4. Synthetic identity model

### 4.1 Principals and devices

Use two fixed, unmistakably synthetic subject identifiers:

- `llp-eval-learner-alpha`
- `llp-eval-learner-beta`

Use two fixed device labels per principal:

- `alpha-device-1`, `alpha-device-2`
- `beta-device-1`, `beta-device-2`

Device labels are test metadata, not authentication authority. The principal is the JWT `sub`. Do not reuse actual account identifiers, email addresses, names, or personal information.

### 4.2 Issuer and audience

**Proposal:**
- issuer (`iss`): `https://llp-eval.local/issuer`
- audience (`aud`): `powersync`
- subject (`sub`): one of the two synthetic IDs above
- algorithm: RS256
- key ID (`kid`): a fixed non-secret identifier for the active evaluation key, e.g. `llp-eval-rs256-1`
- expiry (`exp`): 10 minutes after issuance
- issued-at (`iat`): issuance time
- not-before (`nbf`): optional; if emitted, it must be honored consistently

The issuer string is an identifier, not a claim that public HTTPS hosting exists. It must be identical in minted tokens and API verification policy. The exact accepted issuer behavior/configuration for PowerSync Service `1.32.2-next` must be verified against that pinned version before implementation. If the service version cannot enforce the proposed issuer constraint, stop and return to Lucas; do not silently weaken API-side validation or claim equivalent verification.

No custom role, tenant, or authorization claims are needed for the initial test. The Sync Stream uses `auth.user_id()`, which maps to the verified subject. Device identity must not be used to widen access.

### 4.3 Signing key lifecycle

- Generate one throwaway RSA 2048-bit (or stronger supported) private/public key pair only during the separately approved C1 execution.
- Private key must exist only in a runtime secret mount or ignored local secret location with restrictive permissions. It must never be committed, printed, included in a task result, or placed in a tracked config file.
- The API uses the private key to sign tokens. The JWKS endpoint publishes only the corresponding public RSA parameters (`kty`, `use`, `alg`, `kid`, `n`, `e`).
- Do not use an online key generator, shared HS256 secret, real provider key, or a repository-stored private key.
- For this bounded evaluation, one active key is sufficient. Key rotation, overlap, and revocation are out of scope. If the key must be replaced, stop and request a separately approved operation; do not regenerate automatically.
- A missing key is a failure condition, not permission to generate a replacement outside the approved task.

### 4.4 Token issuance

**Proposal:** expose a local-only token-mint endpoint for the two fixed principals. The endpoint accepts only a principal selector from a hard-coded allowlist and returns a short-lived RS256 token. It must not accept arbitrary claims, arbitrary subjects, arbitrary audiences, or caller-provided signing metadata.

The endpoint is an evaluation convenience, not an authentication service. Restrict it to the local test origin and private API boundary. Do not log token values or Authorization headers. Responses and logs may identify the synthetic principal and token expiry, but never include the bearer token or private key.

The browser obtains a token through the existing loopback Caddy API hostname. The PowerSync Service obtains JWKS from `http://api:3000/api/auth/jwks` over the existing private Compose network; the browser must not call the container-only hostname.

## 5. JWKS endpoint contract

**Route:** `GET /api/auth/jwks`

**Audience:** PowerSync Service on the private Docker network. No host-published API port.

**Response:** standard JWKS JSON object with a `keys` array containing exactly the active public signing key. Include:
- `kty: RSA`
- `use: sig`
- `alg: RS256`
- `kid`: same key ID used in JWT headers
- `n`: base64url-encoded RSA modulus
- `e`: base64url-encoded RSA exponent

Do not include private parameters such as `d`, `p`, `q`, `dp`, `dq`, `qi`, or `oth`.

Operational behavior:
- HTTP 200 and JSON content type when the public key is available.
- No authentication required for this public-key-only endpoint.
- No CORS requirement for PowerSync's server-to-server retrieval.
- No cache longer than the evaluation's key lifecycle; a short cache lifetime (e.g. 60 seconds) is proposed.
- No key material in logs.
- No dynamic key generation on request.
- Missing/invalid key must fail closed and produce a generic server error without leaking filesystem paths or key content.

The exact response schema and URL must be verified by a direct, approved C1 verification task and by PowerSync logs. C0's health-route PASS does not verify JWKS.

## 6. JWT verification policy

The evaluation API must independently verify incoming bearer tokens using the same public key/JWKS set and enforce:
- valid RS256 signature and matching `kid`;
- exact issuer;
- exact audience `powersync`;
- required `sub` from the two-principal allowlist;
- required, valid `exp`; reject expired tokens;
- valid `nbf` when present;
- reasonable clock-skew tolerance, proposed maximum 30 seconds.

Reject missing, malformed, unsupported-algorithm, wrong-key, wrong-issuer, wrong-audience, expired, not-yet-valid, or unknown-subject tokens. Never trust a decoded-but-unverified JWT.

The implementation must pin a maintained JWT/JWK library version compatible with Node 26.15.1 and record it. Package choice/version and lockfile are execution-time implementation details requiring explicit inclusion in the approved C1 task. Do not install packages during this design phase.

**PowerSync-specific check:** verify that `client_auth.jwks_uri` and `audience: [powersync]` are accepted by the exact running service version, and verify whether/where it enforces `iss`. If issuer enforcement is not supported by this service configuration, the owner must explicitly decide whether the test can proceed with API-side issuer validation plus PowerSync signature/audience/expiry validation, or whether a different compatible service configuration is needed. Do not infer support from generic JWT behavior.

## 7. Evaluation API surface

Keep the API minimal and independent of product API code.

| Route | Method | Purpose | Access |
|---|---|---|---|
| `/health` | GET | Existing liveness/readiness check | Local proxy health check |
| `/api/auth/jwks` | GET | Publish public verification key | Private Docker network |
| `/api/auth/token` | POST | Mint token for an allowlisted synthetic principal | Loopback test client only |
| `/api/eval/records` | POST | Accept one synthetic append-only record | Loopback test client with bearer token |

No list, read, update, delete, arbitrary query, debug, admin, registration, or generic SQL endpoint is needed for C1. C2 downloads source rows through PowerSync, not through a new API read endpoint.

### 7.1 Health endpoint

Keep the existing `GET /health` response semantics compatible with the C0 probe. It must not expose environment variables, secrets, key material, database connection strings, filesystem paths, or internal stack traces.

### 7.2 Token endpoint

Request schema: a single `principal` enum containing only the two fixed synthetic IDs.

Response schema: `accessToken`, `tokenType: "Bearer"`, `expiresAt` (UTC timestamp). Never log or echo the token in diagnostics.

Reject all other fields or values. Do not allow the caller to choose `sub`, `iss`, `aud`, `exp`, `alg`, `kid`, or custom claims.

### 7.3 Record write endpoint

Request body proposal:

- `id`: UUID generated by the client and stable across retries.
- `owner_id`: synthetic principal ID; must equal verified JWT `sub`.
- `payload`: bounded JSON object containing only synthetic fixture fields.
- `created_at`: client-observed timestamp, treated as data rather than trusted server time.

The API must:
1. Authenticate and validate the token before processing the body.
2. Derive the authorized owner from verified `sub`.
3. Validate a strict schema, maximum body size, field allowlist, and JSON depth/size limits.
4. Reject a body whose `owner_id` differs from `sub`.
5. Require a stable record ID.
6. Canonicalize the accepted payload deterministically for idempotency comparison.
7. Persist the source record and idempotency outcome atomically.
8. Return a stable success response for a repeated identical request.
9. Return HTTP 409 for the same idempotency identity with a different canonical payload.
10. Never update or delete an already accepted source fact.

The API must not accept a client-supplied principal as authorization evidence. The owner field exists only to satisfy the existing synthetic stream fixture and must match the verified subject.

### 7.4 Idempotency identity and storage

**Proposal:** use the record UUID as the idempotency key for this one-record-per-request fixture. The database uniqueness boundary is the pair `(owner_id, id)`, or a globally unique `id` if that is already the intended fixture contract. Decide one and use it consistently across API validation, SQL constraints, and tests.

Prefer a separate evaluation idempotency ledger/table rather than overloading the source row:
- principal ID;
- record ID;
- canonical payload hash;
- first accepted timestamp;
- stable outcome/status.

Within one PostgreSQL transaction:
- insert the immutable source record;
- insert the idempotency ledger row;
- commit both or neither.

On duplicate:
- same principal + record ID + same canonical payload hash: return the original accepted outcome without another source fact;
- same principal + record ID + different hash: return conflict, leave original source and ledger untouched;
- same record ID under another principal: reject without revealing the other principal's data.

The exact table layout and constraints are to be finalized in the C1 implementation task after inspecting the existing table schema and indexes. Do not alter the existing table's schema in this design phase.

### 7.5 HTTP status behavior

- `200` or `201`: accepted first write (choose one consistently).
- `200`: identical idempotent repeat, with stable outcome.
- `400`: malformed JSON or invalid schema.
- `401`: missing/invalid/expired token.
- `403`: authenticated principal attempts an unauthorized owner.
- `409`: idempotency collision with different payload.
- `413`: body too large.
- `415`: unsupported content type.
- `429`: optional bounded rate limit; only include if implemented and tested.
- `5xx`: unexpected/transient server or database failure; no partial transaction.

Error responses must be structured and generic. Do not reveal SQL, stack traces, key paths, credentials, or another principal's record state.

## 8. PostgreSQL publication and replication readiness

### 8.1 Current gap

C0 reports:
- `wal_level=logical`;
- no existing publications.

The repository's first-initialization script declares `CREATE PUBLICATION powersync FOR ALL TABLES`, but the live database does not currently contain a publication. Do not re-run the initialization script: it also creates roles/databases/tables and is intended for an empty data directory.

### 8.2 Proposal

Create the required publication named exactly `powersync`, scoped only to the synthetic source table used by the current Sync Stream:

```sql
CREATE PUBLICATION powersync FOR TABLE public.llp_test_records;
```

This is narrower than `FOR ALL TABLES` and avoids publishing unrelated tables. PowerSync's PostgreSQL source setup requires the publication name `powersync`. The exact table list must be confirmed against the live stream and database catalog before execution.

The source role already exists according to the scaffold configuration as `powersync_source`, with `REPLICATION` and `BYPASSRLS`; do not recreate it or rotate its password. The existing init script grants SELECT on current and future tables, but C1 must inspect live grants read-only and add only the missing table-level SELECT permission if required. Do not broaden grants to unrelated schemas/tables.

The table currently declares `REPLICA IDENTITY FULL`; preserve it. Do not change it without a specific technical finding and owner approval.

### 8.3 Publication task safety

The later C1 execution task must:
1. Read-only inspect `wal_level`, publication catalog, publication membership, source table existence/owner, replica identity, and source-role privileges.
2. Confirm that no publication named `powersync` already exists before issuing CREATE.
3. If the publication exists with the exact intended table membership, report it and do not recreate it.
4. If it exists with different membership, stop; do not alter or drop it.
5. Create only the named publication for the one approved synthetic table if absent.
6. Grant only missing SELECT permission on that table, if required.
7. Verify publication membership and privileges read-only afterward.

No database restart should be necessary for creating a publication. Do not change `wal_level`, max replication slots, max WAL senders, database roles, passwords, databases, tables, volumes, or persistent service configuration in C1. If a prerequisite differs, stop and return to Lucas.

PowerSync's source setup documentation says the service consumes all changes in the publication, including tables not referenced by Sync Streams; this is why the narrow publication is preferred for the evaluation fixture.

## 9. Network and routing

Keep the current architecture:
- API listens only inside the existing Compose network on its container port.
- PowerSync retrieves JWKS at `http://api:3000/api/auth/jwks`.
- Browser obtains tokens and posts synthetic writes through the existing Caddy loopback boundary, on port 8201.
- PowerSync browser connection uses the existing `sync.localhost` route.
- No API or PostgreSQL host port is added.
- No service binds to LAN/public interfaces.
- No DNS, hosts-file, firewall, proxy, TLS, or port changes.

The exact Caddy route behavior must be inspected before implementation. Proposed routes should preserve the existing `api.localhost` health behavior and route the required API paths to the same API container. If a tracked Caddy config change, service recreation, new port, alternate hostname, or routing approach outside the approved scope is required, stop and ask Lucas. Do not make an unapproved Caddy edit.

CORS must allow only the exact local evaluation client origin required by the approved harness. Do not use wildcard origins with credentials. Exact origin and headers are execution-time details because the evaluation client URL is not fixed in this design.

## 10. Proposed C1 implementation sequence

Keep the future execution handoff small and sequential. These are design steps, not commands or authorization:

1. **C1-A — Read-only preflight:** verify live service/config version, API/Caddy routing, source table, publication catalog, replica identity, and source-role privileges. Redact all secrets.
2. **C1-B — Disposable API and key material:** implement only the four routes above; generate the ephemeral key under approved local secret handling; pin dependencies; no product code.
3. **C1-C — Publication:** create the narrow `powersync` publication and only missing table SELECT grant, after the preflight confirms exact expected state.
4. **C1-D — Verification:** verify JWKS shape, token claims/signature/expiry, API rejection cases, idempotent insert, conflicting duplicate, transaction rollback behavior, publication membership, and no host-published API port.
5. Report C1 results and stop. Do not connect a browser SDK or call `connect()`; that is C2.

Lucas may choose to split C1-B and C1-C into distinct approvals if the implementation/API and database mutations should be separately gated. Recommendation: separate them, because API/key changes and PostgreSQL publication/grant changes have different side effects.

## 11. Acceptance criteria

C1 is complete only when all are demonstrated with synthetic fixtures:

### Identity/JWKS
- JWKS endpoint returns exactly the public active RS256 key.
- No private key material appears in responses, logs, Git, or task reports.
- A valid token verifies and contains the exact issuer, audience, subject, issued-at, and expiry.
- Wrong signature, wrong `kid`, wrong issuer, wrong audience, expired token, not-yet-valid token, and unknown subject are rejected by the API.
- PowerSync Service accepts the valid test token and rejects invalid tokens according to the exact version's supported validation policy; issuer enforcement limitation, if any, is explicitly reported.

### API and persistence
- Only the two allowlisted synthetic subjects can obtain tokens.
- API derives principal from verified JWT and rejects mismatched owner IDs.
- Invalid schemas and oversized payloads are rejected without database mutation.
- First valid write creates exactly one immutable source row and one idempotency outcome.
- Identical retry creates no duplicate row and returns a stable accepted outcome.
- Same key/different payload returns conflict and leaves the original row unchanged.
- Database failure rolls back both source and idempotency writes.
- No endpoint permits arbitrary reads, updates, deletes, or SQL.

### PostgreSQL
- Publication `powersync` exists and includes only the approved synthetic source table.
- PowerSync source role has only the required SELECT access for the fixture and required replication privilege.
- `wal_level=logical` remains unchanged.
- Existing database, roles, volumes, and records are preserved.

### Isolation
- All services remain local/private.
- Existing loopback host binding remains exactly `127.0.0.1:8201`.
- No host API/PostgreSQL port is added.
- No external/cloud endpoint is contacted.
- No real learner or personal data is used.

Any unmet acceptance criterion is reported as FAIL, PARTIAL, or INCONCLUSIVE with evidence. Do not claim C1 PASS based only on HTTP health or successful API startup.

## 12. Stop conditions

Stop immediately and preserve all state if:
- a real or potentially identifying user/learner record appears;
- the live database/table/publication state differs from the approved assumptions;
- an unexpected publication exists or its membership is broader than proposed;
- the service version cannot validate the required JWT claims safely;
- private key material would need to be committed, printed, or exposed;
- API routes require public/LAN binding, a port change, or unapproved Caddy changes;
- a dependency, image, or service version needs to change;
- any persistent volume/database needs recreation, reset, or destructive migration;
- an unexpected database grant, role, or table change is required;
- a command or side effect differs from the separately approved task;
- the test would contact a non-local endpoint.

No automatic retry, fallback identity provider, alternate JWT algorithm, broad publication, broad grant, credential regeneration, cleanup, or repair.

## 13. Open decisions for Lucas

1. Approve RS256 and the proposed 10-minute token lifetime for this disposable evaluation?
2. Approve the exact synthetic principal IDs?
3. Approve a `powersync` publication limited to `public.llp_test_records`, rather than the scaffold script's `FOR ALL TABLES` publication?
4. Approve the proposed API route surface and local token-mint endpoint?
5. Approve splitting the future C1 execution into separate API/key and PostgreSQL publication tasks?
6. If PowerSync `1.32.2-next` cannot enforce issuer validation from this configuration, should C1 stop for a configuration/version decision rather than proceed with a reduced validation guarantee?

These are design approvals only. Even if Lucas approves this specification, execution still requires exact task handoffs and separate approval for each consequential operation.

## 14. Technical references

- PowerSync Authentication Overview: https://docs.powersync.com/configuration/auth/overview
- PowerSync Custom JWT / Development Tokens: https://docs.powersync.com/configuration/auth/development-tokens
- PowerSync PostgreSQL Source Setup: https://docs.powersync.com/configuration/source-db/setup
- PowerSync Sync Stream Auth Parameters: https://docs.powersync.com/sync/streams/parameters
- PowerSync Self-Hosted Configuration: https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- PostgreSQL CREATE PUBLICATION: https://www.postgresql.org/docs/current/sql-createpublication.html

External documentation is reference material only. Version-specific behavior must be checked against the actual pinned local service version before execution.

---

**Review request:** Lucas should review the proposals and open decisions in Sections 4–10 and 13. This document is not an execution handoff.
