# LLP-HOST-005 — Local Docker Files and Next Execution Gates

Status: **Files approved and published; local execution NOT approved**  
Branch: `design/v0-plan-revision-2`  
Decision: LLP-DEC-015

## Approval

Lucas's relayed decision: **“Approve files only.”** It authorizes repository files only. It does not authorize Claude to create local files, generate secrets, pull images, execute Docker, create volumes/databases, start/stop services, run browser tests, expose LAN/internet access, install software, trigger CI, create PR or merge.

## Script naming resolution

All operational scripts are Bash: `create-env.sh`, `backup.sh`, `restore.sh`, `healthcheck.sh`. There is no `backup.ps1`. Invoke from WSL Ubuntu on Windows and directly on Linux.

## Existing PowerSync gates

LLP-DEC-013/014 remain authoritative:
- LLP-POWERSYNC-LOCAL-001 = Phase B OPFS/browser evaluation, without Docker.
- LLP-POWERSYNC-LOCAL-002 = Phase C local PostgreSQL + PowerSync + disposable API evaluation.
- Phase B/C are independent approvals; neither is approved by this publication.

The branch's existing `handoff/CURRENT.md` still describes a different LLP-ARCH-001 handoff on `main`, based on `430779d8b110cdd6508074988905437c1464c741`. It contains neither LOCAL task and is not a valid handoff for this branch. It is intentionally unchanged to avoid rewriting an unrelated handoff. This task-specific document governs LLP-HOST-005. Updating the global CURRENT pointer should be a deliberate separate publication.

## Next task — LLP-POWERSYNC-LOCAL-002 preflight (Phase C)

**REQUIRES NEW EXPLICIT LUCAS APPROVAL. Do not execute before approval.**

This task covers only local .env generation, image pulls, Compose startup and health verification. It does not authorize the full Phase C acceptance suite.

### Environment

Windows 10; Docker Desktop installed; WSL2 Ubuntu default distribution (runner-reported read-only facts). Use existing canonical checkout/distribution. Branch `design/v0-plan-revision-2`; shell Bash in WSL Ubuntu. No Git mutation or repository file writes.

### Permission and network

Permission category: `execution_output`, including local filesystem writes, Docker resource creation and image registry pulls only after approval. No cloud, browser automation, CI or external learner-data endpoint.

### Preconditions (read-only)

From existing checkout root:
```bash
set -Eeuo pipefail
git branch --show-current
git rev-parse HEAD
git status --short
docker version
docker compose version
test ! -e infra/local/.env
```
Expected branch: `design/v0-plan-revision-2`; expected HEAD: the exact `origin/design/v0-plan-revision-2` head recorded in Lucas's execution approval. Claude must compare local HEAD to that approved SHA before proceeding. Report status and preserve pre-existing changes. Do not stash/reset/clean/checkout/pull. If .env exists, stop without reading/overwriting it. If resources already exist, stop; do not reuse/remove them.

Also run these read-only resource checks:
```bash
docker compose --env-file infra/local/.env.example -f infra/local/compose.yaml ps --all
docker volume ls --filter label=com.docker.compose.project=language-learning-platform-local
docker network ls --filter label=com.docker.compose.project=language-learning-platform-local
```
Expected: no containers, volumes or network for this Compose project. If any are listed, stop and report names; do not inspect contents or remove/reuse them.

### Step 1 — create local .env (secret writes; approval required)

From repo root:
```bash
cd infra/local
bash scripts/create-env.sh
test -s .env
stat -c '%a %n' .env
```
Expected output: `LOCAL_ENV_CREATED: infra/local/.env (secret values not displayed)`; `stat` must report mode `600`. It generates four independent 256-bit hex passwords. Never print, cat, upload, paste or report values. If mode 600 is not supported by the checkout filesystem, stop and report; do not change ACLs or move the checkout. Stop if creation fails; never overwrite.

### Step 2 — Compose validation (no services started)

```bash
docker compose --env-file .env -f compose.yaml config --quiet
```
Expected exit code 0.

### Step 3 — pull images (network side effect)

```bash
docker compose --env-file .env -f compose.yaml pull postgres api powersync proxy
```
Expected all four explicit tags pulled. Record image IDs/digests in runner report only; don't change repository tags or add digest pins.

### Step 4 — start services (creates local resources)

```bash
docker compose --env-file .env -f compose.yaml up -d --no-build
```
Expected four services, one bridge network, three named volumes (`postgres_data`, `caddy_data`, `caddy_config`), two DBs and synthetic fixture. Only Caddy publishes `127.0.0.1:<LOCAL_HTTP_PORT>->80/tcp`.

### Step 5 — health verification

```bash
docker compose --env-file .env -f compose.yaml ps
bash scripts/healthcheck.sh
docker compose --env-file .env -f compose.yaml logs --no-color --tail 100 postgres powersync api proxy
```
Expected PostgreSQL, API placeholder and PowerSync healthy; Caddy running; API and PowerSync liveness HTTP 200; marker `LOCAL_HEALTHCHECK_PASS`.

### Execution controls

- Overall timeout: 600 seconds.
- Expected exit code: 0 for every command; any non-zero exit stops the task.
- Automatic retries: none.
- Continue after failure: no.
- Preserve all created state for diagnosis; no automatic cleanup.

### Side effects

Create local .env with four random secrets; download four images; create one bridge network and three volumes; initialize two local DBs and synthetic table/publication; start four local containers; bind proxy only to 127.0.0.1:8080 (or configured localhost port). No Git changes, LAN/public port, firewall/router, cloud, CI, browser automation or real learner data.

### Stop conditions

Stop on precondition mismatch, existing .env/resources, command failure, unexpected binding, health failure or config error. Preserve state. No retries, repair, file edits, volume deletion, down -v, prune or Git mutation. Report exact command/output/exit code, branch/HEAD and status.

### Cleanup

Not included. Stopping/removing containers, networks or volumes needs separate approval. Never delete named volumes in this task.

## After preflight

Full Phase C is not ready: API is health-only and JWKS issuer is OPEN. A later task must implement/approve synthetic JWT issuance and disposable write API, then specify retry/idempotency/rejection, principal isolation, two-device convergence, restart and schema-evolution tests from LLP-POWERSYNC-ACCEPT-001.

## Phase B — LLP-POWERSYNC-LOCAL-001

Phase B remains independent and unapproved. It tests OPFS persistence without calling `connect()`, per LLP-POWERSYNC-ACCEPT-001, and does not need Docker. A separate handoff must specify exact browser/device actions before Lucas approves.
