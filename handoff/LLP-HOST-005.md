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

## LOCAL-002 execution result

**PASS.** The corrected local stack is running. PostgreSQL, API placeholder and PowerSync reported healthy; Caddy is running and bound only to `127.0.0.1:8201`. The healthcheck emitted `LOCAL_HEALTHCHECK_PASS`.

Final resources reported: four containers, three named volumes and one project network. The unrelated `open-webui` project was untouched. The current machine-specific port override is `LOCAL_HTTP_PORT=8201` in ignored `infra/local/.env`; Compose continues to default to 8080.

No runner reports were written for LOCAL-003, LOCAL-002A or LOCAL-002. The result above is based on Lucas's relayed execution report. Do not infer missing command-level evidence or reconstruct it.

No cleanup is authorized. Preserve the current containers, volumes, network and .env. Do not change the port, restart/recreate services, or run additional acceptance tests without the corresponding approval.

## Remaining Phase C work

The current stack is only a local infrastructure baseline. The API remains a health-only placeholder and the configured JWKS issuer is unresolved. Full Phase C acceptance remains gated on the disposable authenticated API/JWT design and the separately specified acceptance suite. OQ-013 and OQ-014 remain open; hosting provider choice remains Lucas's decision.

## Phase B — LLP-POWERSYNC-LOCAL-001

Phase B remains independent and unapproved. It tests OPFS persistence without calling `connect()`, per LLP-POWERSYNC-ACCEPT-001, and does not need Docker. A separate handoff must specify exact browser/device actions before Lucas approves.
