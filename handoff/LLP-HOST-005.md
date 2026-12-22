# LLP-HOST-005 — Local Docker Files and LOCAL-002 Execution Handoff

Status: **LOCAL-002 PASS; host-specific port override documented.**
Branch: `design/v0-plan-revision-2`
Decision: LLP-DEC-015

## Approval and scope

Lucas approved the original local scaffold files and separately approved LOCAL-002 execution. After the initial image-tag failure, the PowerSync tag was corrected to `journeyapps/powersync-service:1.32.2-next` and the subsequent LOCAL-002 run passed.

Final runtime state reported by Lucas: PostgreSQL, API and PowerSync healthy; Caddy running on `127.0.0.1:8201`; healthcheck marker `LOCAL_HEALTHCHECK_PASS`. Four containers, three named volumes and one project network exist. The unrelated `open-webui` project was left untouched. The ignored `infra/local/.env` exists with mode `600` and has `LOCAL_HTTP_PORT=8201`. No run reports were written for LOCAL-003, LOCAL-002A or LOCAL-002; this documentation records the result relayed by Lucas, not independent runner artifacts.

The stable PowerSync `1.32.2` tag was not found; `1.32.2-next` was verified for linux/amd64 and linux/arm64 and used for the successful run.

## Host port selection

The Compose default remains `8080`. On Lucas's Windows/WSL2 machine, Windows excluded TCP ranges caused bind failures on the earlier candidate ports; the working local override is `LOCAL_HTTP_PORT=8201` in the ignored `infra/local/.env`. The .env file is machine-local configuration and must not be committed.

To inspect Windows TCP excluded ranges:

```powershell
netsh interface ipv4 show excludedportrange protocol=tcp
netsh interface ipv6 show excludedportrange protocol=tcp
```

Choose a candidate outside all applicable excluded ranges and check for a listener:

```powershell
Get-NetTCPConnection -State Listen -LocalPort <candidate> -ErrorAction SilentlyContinue
```

An empty listener query does not mean a port is outside Windows excluded ranges. Keep any machine-specific override in the ignored .env; do not alter the Compose default. A future port change requires separate explicit approval.

## Script naming resolution

All operational scripts are Bash: `create-env.sh`, `backup.sh`, `restore.sh`, `healthcheck.sh`. There is no `backup.ps1`. Invoke from WSL Ubuntu on Windows and directly on Linux.

## Existing PowerSync gates

LLP-DEC-013/014 remain authoritative:
- LLP-POWERSYNC-LOCAL-001 = Phase B OPFS/browser evaluation, without Docker.
- LLP-POWERSYNC-LOCAL-002 = Phase C local PostgreSQL + PowerSync + disposable API evaluation.
- Phase B/C are independent approvals; neither approval authorizes the full Phase C acceptance suite.

## Next task — LLP-POWERSYNC-LOCAL-002 retry (Phase C preflight)

**REQUIRES A NEW EXPLICIT LUCAS APPROVAL. Do not execute before approval.**

This retry covers only image pulls, Compose startup and health verification. It does not authorize the full Phase C acceptance suite.

### Environment and baseline

Windows 10; Docker Desktop + WSL2 Ubuntu. Use the existing canonical checkout/distribution. Branch `design/v0-plan-revision-2`; shell Bash in WSL Ubuntu. No Git mutation or repository file writes.

Expected branch HEAD must be the exact commit SHA Lucas approves for this retry. Compare local HEAD to that SHA before proceeding. Preserve pre-existing changes. Do not stash/reset/clean/checkout/pull.

### Preconditions (read-only)

From existing checkout root:
```bash
set -Eeuo pipefail
git branch --show-current
git rev-parse HEAD
git status --short
docker version
docker compose version
test -s infra/local/.env
test "$(stat -c '%a' infra/local/.env)" = "600"
```

Do not display, cat, upload, paste, hash, or report secret values. Do not rerun `create-env.sh`; the existing .env is intentional and must be preserved. If it is missing or its mode is not exactly 600, stop and report. Do not overwrite or regenerate it.

Run read-only resource checks:
```bash
docker compose --env-file infra/local/.env -f infra/local/compose.yaml ps --all
docker volume ls --filter label=com.docker.compose.project=language-learning-platform-local
docker network ls --filter label=com.docker.compose.project=language-learning-platform-local
```
Expected: no containers, volumes or network for this Compose project. If any are listed, stop and report names; do not inspect contents or remove/reuse them. Do not touch unrelated projects, especially `open-webui`.

### Step 1 — Compose validation (no services started)

From repository root:
```bash
docker compose --env-file infra/local/.env -f infra/local/compose.yaml config --quiet
```
Expected exit code 0.

### Step 2 — pull images (network side effect)

```bash
docker compose --env-file infra/local/.env -f infra/local/compose.yaml pull postgres api powersync proxy
```
Expected all four explicit tags pulled, including `journeyapps/powersync-service:1.32.2-next`. Record image IDs/digests in runner report only; don't change repository tags or add digest pins.

### Step 3 — start services (creates local resources)

```bash
docker compose --env-file infra/local/.env -f infra/local/compose.yaml up -d --no-build
```
Expected four services, one bridge network, three named volumes (`postgres_data`, `caddy_data`, `caddy_config`), two DBs and synthetic fixture. Only Caddy publishes `127.0.0.1:<LOCAL_HTTP_PORT>->80/tcp`.

### Step 4 — health verification

```bash
docker compose --env-file infra/local/.env -f infra/local/compose.yaml ps
bash infra/local/scripts/healthcheck.sh
docker compose --env-file infra/local/.env -f infra/local/compose.yaml logs --no-color --tail 100 postgres powersync api proxy
```
Expected PostgreSQL, API placeholder and PowerSync healthy; Caddy running; API and PowerSync liveness HTTP 200; marker `LOCAL_HEALTHCHECK_PASS`.

### Execution controls

- Overall timeout: 600 seconds.
- Expected exit code: 0 for every command; any non-zero exit stops the task.
- Automatic retries: none.
- Continue after failure: no.
- Preserve all created state for diagnosis; no automatic cleanup.

### Side effects

Download four images; create one bridge network and three volumes; initialize two local DBs and synthetic table/publication; start four local containers; bind proxy only to `127.0.0.1:8201` on the current machine (`8080` remains the Compose default). No Git changes, LAN/public port, firewall/router, cloud, CI, browser automation or real learner data.

### Stop conditions

Stop on precondition mismatch, missing/insecure .env, existing project resources, command failure, unexpected binding, health failure or config error. Preserve all state. No retries, repair, file edits, volume deletion, down -v, prune or Git mutation. Report exact command/output/exit code, branch/HEAD and status.

### Cleanup

Not included. Stopping/removing containers, networks or volumes needs separate approval. Never delete named volumes in this task.

## After preflight

Full Phase C is not ready: API is health-only and JWKS issuer is OPEN. A later task must implement/approve synthetic JWT issuance and disposable write API, then specify retry/idempotency/rejection, principal isolation, two-device convergence, restart and schema-evolution tests from LLP-POWERSYNC-ACCEPT-001.

## Phase B — LLP-POWERSYNC-LOCAL-001

Phase B remains independent and unapproved. It tests OPFS persistence without calling `connect()`, per LLP-POWERSYNC-ACCEPT-001, and does not need Docker. A separate handoff must specify exact browser/device actions before Lucas approves.
