# LLP-PHASEC-C1-ISSUER-INVESTIGATION-PLAN-001 — PowerSync-Side Issuer Enforcement

**Status:** Investigation plan only. No execution or environment-change authority.  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Target branch:** `design/v0-plan-revision-2`  
**Decision:** Lucas selected option 1: investigate a different PowerSync version or configuration that demonstrably enforces issuer validation. Do not weaken the requirement and do not substitute API-side validation.

## Summary for Lucas

Determine whether any supported PowerSync Service version/configuration can enforce the exact JWT `iss` value required by the approved C1 design, alongside RS256 signature, JWKS key selection, audience, and expiry validation.  
Use version-pinned official documentation, source code, schemas, release artifacts, and tests; distinguish proven behavior from undocumented assumptions.  
No image pull, install, container operation, local inspection, token/API request, configuration edit, or implementation is authorized by this plan.  
Return a recommendation and evidence to Lucas; C1-B remains blocked until the issuer requirement is demonstrably satisfied and a separate execution task is approved.

## 1. Scope and authority

This is a GPT-led technical investigation plan. GPT may research public PowerSync documentation and source repositories. It may inspect publicly available version tags, release notes, source, configuration schemas, and tests.

Claude has **no command to run** for this plan. Do not ask Claude to inspect the local image, run Docker commands, inspect files, pull images, install tools, change configuration, mint tokens, call APIs, or connect the PowerSync SDK. If a later investigation genuinely requires local read-only inspection, publish a separate exact task and obtain Lucas's approval first.

This plan does not authorize:
- Docker image pulls, builds, starts, stops, restarts, or container recreation;
- package installs, downloads to the local environment, or version changes;
- changes to Compose, PowerSync YAML, API code, keys, secrets, ports, network, or volumes;
- token minting, JWKS/API requests, PowerSync SDK use, or `connect()`;
- database changes, publication changes, role/grant changes, or SQL;
- Git operations by Claude, CI, PRs, merges, or deployment.

The pending publication discrepancy and C1-A2 read-only reconciliation are separate. Do not conflate their outcomes with this issuer investigation.

## 2. Immutable security requirement

The accepted design in `handoff/LLP-PHASEC-C1-DESIGN-001.md` proposes:
- issuer: `https://llp-eval.local/issuer`;
- audience: `powersync`;
- algorithm: RS256;
- public-key verification through JWKS;
- short-lived tokens (10 minutes);
- synthetic principals only.

The required PowerSync-side validation must reject a token with a valid signature and audience but an incorrect `iss`. It must also reject a token with a correct issuer but an invalid signature, wrong audience, expired/not-yet-valid timestamps, or an untrusted key.

API-side validation is independently required but is not a substitute. No design may downgrade to signature + audience only, accept arbitrary issuers, or rely on the client to validate issuer.

If a candidate only checks issuer for a special auth-provider mode, establish whether that mode can enforce the exact approved issuer while preserving RS256/JWKS and all other requirements. Do not treat a substring/project-ID check as exact issuer matching.

## 3. Initial evidence already observed (not a final conclusion)

The current official self-hosted configuration page documents `client_auth.jwks_uri`, `client_auth.jwks`, and `client_auth.audience`; it does not document a general issuer field:
- https://docs.powersync.com/configuration/powersync-service/self-hosted-instances

The current official authentication overview describes JWT-based client authentication:
- https://docs.powersync.com/configuration/auth/overview

A public source search in `powersync-ja/powersync-service` found issuer-related logic in `packages/service-core/src/auth/utils.ts` associated with a Supabase-specific project-ID check. A separate search result for `packages/types/src/config/PowerSyncConfig.ts` showed the `client_auth` schema beginning with JWKS settings, but did not establish a general issuer option:
- https://github.com/powersync-ja/powersync-service/blob/934685d69037b0233620a1c1897692a94daa6006/packages/service-core/src/auth/utils.ts
- https://github.com/powersync-ja/powersync-service/blob/934685d69037b0233620a1c1897692a94daa6006/packages/types/src/config/PowerSyncConfig.ts

The source commit above is a current public repository snapshot, **not yet mapped to the running Docker image**. A GitHub contents lookup using the literal ref `1.32.2-next` returned no matching commit. This does not prove that the Docker tag has no corresponding source commit; it means the mapping remains unestablished.

These observations justify investigation, not a conclusion that issuer validation is impossible.

## 4. Investigation questions

Answer each with version-specific evidence:

1. What source commit, release, or build corresponds to the exact running image digest reported by C1-A (`sha256:bcbc01cd44edf7ad431a0b765266d4f664fe8140034a7254f8a58c085e9f2141`) and tag `journeyapps/powersync-service:1.32.2-next`?
2. In that exact version, where is the client JWT verified? Does the verification path compare the token's `iss` claim against an expected issuer?
3. If issuer validation exists, what exact supported configuration controls it? Is it part of the documented and schema-validated self-hosted configuration?
4. Is issuer matching exact, including scheme/path, or is it a provider-specific heuristic such as a Supabase project-ID check?
5. Does the candidate continue to support asymmetric RS256 verification using the configured JWKS URI/static JWKS and the approved audience?
6. Are there version-pinned automated tests proving rejection of a wrong issuer while accepting the exact expected issuer?
7. Which released/stable or otherwise supportable PowerSync version first contains the required behavior? Is it compatible with the existing source DB, storage DB, Sync Streams, and current deployment assumptions?
8. If no supported configuration/version offers the required guarantee, what supported architecture or product-level alternative can enforce issuer validation inside the service boundary? Do not propose a proxy/API check as equivalent unless it is demonstrably the component that authenticates every PowerSync client connection before PowerSync accepts it, and Lucas explicitly approves that architecture.

## 5. Evidence standard

A candidate is **PROVEN** only if all are true:

- The exact candidate release/build is identified by immutable version and source commit or image digest.
- The actual authentication code path enforces exact `iss` equality against an independently configured expected value (or an equally strong, explicitly justified standards-compliant issuer-validation mechanism).
- The setting is accepted by that release's self-hosted config schema and documented or otherwise supported by the vendor.
- Version-pinned tests or vendor documentation establish rejection of wrong-issuer tokens.
- Signature, RS256 algorithm constraints, JWKS key selection, audience, expiry, and not-before validation remain enforced.
- No issuer weakening, bypass mode, API-only validation, or undocumented monkey-patching is required.

Classify evidence as:
- **PROVEN:** every criterion above has direct evidence.
- **PARTIAL:** promising implementation evidence exists, but one or more criteria (release mapping, config support, tests, or vendor support) are missing.
- **NOT SUPPORTED:** the examined version/configuration demonstrably lacks the required behavior.
- **UNRESOLVED:** evidence is insufficient or contradictory.

Do not upgrade PARTIAL or UNRESOLVED to PROVEN based only on a schema field name, a generic JWT library's capabilities, a moving `main` branch, an unpinned docs page, a token accepted in a single happy-path test, or API-side validation.

## 6. Research sequence

1. Inspect official PowerSync release/tag history and map candidate releases to immutable source commits.
2. Locate the exact running image's source/build provenance if publicly available. If it cannot be mapped, say so; do not infer from a similar version.
3. Inspect the version-pinned auth verification implementation, configuration types/schema, and auth tests.
4. Search official docs and release notes for issuer configuration or issuer-validation behavior.
5. Identify candidate versions/configurations and repeat the same evidence review for each.
6. Compare compatibility and operational impact without proposing or performing an upgrade.
7. Produce a concise decision report with direct source links, commit/tag identifiers, exact relevant code/test behavior, and unresolved gaps.

Public source inspection is permitted. Do not fetch or run container images, install packages, execute candidate binaries, or contact a running service as part of this plan.

## 7. Required result

Return:

```text
LLP-PHASEC-C1-ISSUER-INVESTIGATION-001-RESULT

Status: PROVEN / PARTIAL / NOT SUPPORTED / UNRESOLVED

1. Exact running image provenance mapping (or why unavailable)
2. Candidate PowerSync versions/configurations investigated
3. Exact issuer-validation behavior and code path per candidate
4. Exact supported configuration/schema field, if any
5. Version-pinned tests and wrong-issuer rejection evidence
6. RS256/JWKS/audience/expiry compatibility
7. Vendor support/documentation status
8. Compatibility and operational risks (analysis only)
9. Recommended candidate, or explicit no-go
10. Evidence URLs and commit/tag identifiers
11. Confirmation: no local execution, image pull, install, service/API/token request, or environment change
```

Include negative findings and confidence. Quote only short excerpts; prefer precise paraphrase and line-linked source URLs.

## 8. Exit criteria and next approval gate

- **PROVEN candidate:** GPT presents the evidence and a version/configuration proposal to Lucas. No upgrade or configuration change occurs until Lucas approves a separate exact task.
- **PARTIAL or UNRESOLVED:** keep C1-B blocked; identify the missing evidence and propose the smallest next research step. If local inspection is needed, request approval through a separate task.
- **NOT SUPPORTED:** return to Lucas with the evidence and alternatives. Do not weaken the requirement or implement a workaround.

C1-A2 remains independently pending. C1-C remains blocked by the publication discrepancy. C1-B remains blocked until issuer enforcement is PROVEN and Lucas approves its implementation task.

**This document authorizes research planning only. Claude must run nothing.**
