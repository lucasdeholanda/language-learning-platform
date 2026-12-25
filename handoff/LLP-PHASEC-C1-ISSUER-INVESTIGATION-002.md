# LLP-PHASEC-C1-ISSUER-INVESTIGATION-002 — Read-only options A–D investigation

**Status:** READ-ONLY — AUTHORIZED UNDER STANDING ORDER  
**Repository:** lucasdeholanda/language-learning-platform  
**Branch:** design/v0-plan-revision-2  
**Expected starting HEAD:** a572c5b12161b95d09c6a34956a77468690ee1a6  
**Working directory:** Existing canonical checkout, repository root, WSL Ubuntu

## Summary for Lucas

This task gathers local PowerSync image provenance and public release metadata, then supports evaluation of issuer paths A–D.
It is strictly read-only: no image pull, container lifecycle action, install, token/API request, config edit, database operation, or repository mutation.
The approved requirement remains unchanged: PowerSync itself must reject a wrong JWT issuer while retaining RS256/JWKS, audience, expiry, and not-before validation.
Claude reports evidence only; GPT evaluates version-pinned source/tests and recommends the smallest supported path.

## 1. Fixed security requirement

The existing result handoff/LLP-PHASEC-C1-ISSUER-INVESTIGATION-001-RESULT.md is PARTIAL: PowerSync v1.32.2's generic self-hosted verifier does not enforce an expected issuer; its schema has no general issuer field; Supabase-specific project-ID diagnostics are not exact generic issuer enforcement; and the local image digest is not conclusively tied to an immutable source commit.

The approved expected issuer remains https://llp-eval.local/issuer; audience powersync; asymmetric RS256; configured JWKS; synthetic principals only. PowerSync-side issuer rejection is mandatory. API-side validation, client-side checks, and issuer omission are not substitutes.

A candidate is acceptable only with version-pinned evidence for:
1. Exact release/build and source commit or image digest.
2. Exact expected-issuer enforcement in PowerSync's client-auth verification path.
3. A supported self-hosted configuration field/schema.
4. A negative test or vendor evidence rejecting a wrong issuer with otherwise valid signature/key/audience.
5. Retained RS256, JWKS selection, audience, expiry, and not-before validation.
6. Vendor support and compatibility with the existing source DB, storage DB, and Sync Streams architecture.

## 2. Paths to investigate

**A — Newer/alternate PowerSync release (first priority).** Find the earliest currently supported release with a documented/schema-supported expected-issuer setting and exact enforcement. Identify immutable tag, source commit, image provenance, tests, release status, and compatibility. A release note or field name alone is insufficient.

**B — Identity-provider issuer alignment (conditional).** Determine whether the identity provider can issue an issuer accepted by a PowerSync mode that itself validates that issuer. This is acceptable only if PowerSync has vendor-supported native validation and rejects an incorrect issuer. Changing token iss to something PowerSync accepts when it does not validate iss is NOT a solution. Do not change provider settings, keys, issuer, or tokens.

**C — Another supported PowerSync authentication mode/configuration.** Determine whether an officially supported mode provides native exact issuer validation while preserving RS256/JWKS and audience. Prove the check occurs at the PowerSync authentication boundary. API-only checks, provider-specific heuristics, substring checks, and undocumented options are insufficient.

**D — Replace PowerSync if A–C fail.** Identify credible sync alternatives enforcing issuer inside the component authenticating sync connections. Compare native issuer enforcement, RS256/JWKS, audience/temporal checks, PostgreSQL logical replication, local self-hosting, offline/client sync support, operational burden, migration cost, and licensing. Research only; no install, prototype, migration, or selection.

## 3. Exact commands — read-only

Run from the existing repository root in WSL Ubuntu. Do not change branches, modify files, create temporary files, or run unlisted commands. Capture exact output and exit code for each command.

### Command 1 — repository identity

~~~bash
printf '%s\n' '=== REPOSITORY IDENTITY ==='
pwd
git rev-parse --show-toplevel
git branch --show-current
git rev-parse HEAD
git status --short
~~~

Expected branch design/v0-plan-revision-2 and HEAD a572c5b12161b95d09c6a34956a77468690ee1a6. If either differs, stop before Command 2. Report a dirty tree exactly; do not modify it.

### Command 2 — existing PowerSync container metadata only

~~~bash
set -eu
printf '%s\n' '=== EXISTING COMPOSE SERVICE ID ==='
powersync_id="$(docker compose -f infra/local/compose.yaml ps -q powersync)"
if [ -z "$powersync_id" ]; then
  printf '%s\n' 'BLOCKED: no existing PowerSync Compose container ID'
  exit 20
fi
printf 'container_id=%s\n' "$powersync_id"
docker inspect --format 'container={{.Id}} image={{.Config.Image}} image_id={{.Image}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} restart_count={{.RestartCount}}' "$powersync_id"
~~~

Reads Docker metadata only. Do not print Config.Env, command arguments, secret-bearing labels, mounts, logs, or filesystem contents. If the service cannot be identified, stop.

### Command 3 — inspect already-present image; never pull

~~~bash
docker image inspect journeyapps/powersync-service:1.32.2-next --format 'image_id={{.Id}} repo_digests={{json .RepoDigests}} labels={{json .Config.Labels}}'
~~~

If absent, report and stop. Do not run docker pull/build/run/create. Report image ID, RepoDigests, and non-secret OCI/source/version labels only. Redact any credential, token, password, private URL, or secret-bearing label value. Never inspect environment variables.

### Command 4 — immutable public source tags

~~~bash
git ls-remote --tags --refs https://github.com/powersync-ja/powersync-service.git 'refs/tags/v*'
~~~

Public Git read only. Preserve relevant tag names and commit IDs exactly. Do not clone or fetch repository objects. Do not infer support status from tag names alone.

### Command 5 — recent public release metadata

~~~bash
curl --fail --silent --show-error --location \
  -H 'Accept: application/vnd.github+json' \
  -H 'X-GitHub-Api-Version: 2022-11-28' \
  'https://api.github.com/repos/powersync-ja/powersync-service/releases?per_page=30' |
python3 -c 'import json,sys; data=json.load(sys.stdin); [print(json.dumps({k:r.get(k) for k in ("tag_name","name","draft","prerelease","published_at","target_commitish","html_url")}, sort_keys=True)) for r in data]'
~~~

Unauthenticated public GitHub API GET. Do not add credentials/authorization headers. If curl or Python is unavailable, stop; do not install or substitute tools.

## 4. GPT-led source and vendor evaluation

Commands 1–5 establish local metadata and public release references; they do not prove issuer behavior. After Claude reports, GPT must inspect version-pinned source, schemas, tests, and vendor docs for A–D.

For each PowerSync candidate inspect:
- self-hosted client-auth schema and config parsing;
- actual client JWT verification path;
- exact issuer comparison and expected-value configuration;
- wrong-issuer negative test with otherwise valid RS256/JWKS/audience;
- algorithm allowlist, JWKS selection, audience, expiry, and not-before;
- vendor support, release status, and immutable image provenance.

For B, research official identity-provider documentation only; no settings change or token minting. For C, prove enforcement at the PowerSync authentication boundary for every sync connection. For D, use primary vendor documentation/source. No install, deployment, migration, or architecture selection.

## 5. Prohibitions

Only Commands 1–5 are authorized. No repository/Git writes; Docker pull/build/run/create/start/stop/restart/rm/down/up; package install or source download; .env/credential/secret/private-key/token/application-row/payload access; container environment printing; database/SQL/publication/slot/WAL/role/grant operations; API/JWKS/token/PowerSync requests; token minting or SDK connect; issuer/audience/algorithm/key/provider/config changes; CI, Actions, deployment, or replacement.

No retries or substitute commands. On failure or unexpected output, stop and report exact command, output, exit code, and any side effect. There should be no side effects.

## 6. Required result

~~~text
LLP-PHASEC-C1-ISSUER-INVESTIGATION-002-RESULT
Status: PASS / PARTIAL / BLOCKED

1. Starting repository root, branch, HEAD, and git status.
2. Command 2: container ID, image reference/ID, state, health, restart count.
3. Command 3: local image ID, RepoDigests, non-secret provenance labels; absent/redacted fields.
4. Command 4: exact relevant public tags and commit IDs.
5. Command 5: recent release metadata, tag, prerelease status, date, source target.
6. Commands not run and reasons.
7. Confirmation: no file/Git changes, image pull/lifecycle action, install/download, secrets read/printed, DB/API/JWKS/token/SDK request, or config/provider change.
8. Unexpected output or environmental limitation.

GPT follow-up:
A. Candidate releases and rationale.
B. A: native issuer validation evidence/verdict.
C. B: provider alignment evidence and whether PowerSync still enforces issuer.
D. C: supported mode/deployment evidence/verdict.
E. D: replacement candidates if A–C fail.
F. Recommendation, confidence, evidence gaps, and whether Lucas must decide.
~~~

## 7. Exit and next gate

Claude may run Commands 1–5 under the standing authorization for non-dangerous read-only work. GPT evaluates version-pinned evidence afterward. C1-B remains BLOCKED until a candidate meets Section 1. No version change, image pull, install, config/provider change, token issuance, service request, or migration is authorized. If no supported A/B/C path exists, GPT presents D and its trade-offs to Lucas.
