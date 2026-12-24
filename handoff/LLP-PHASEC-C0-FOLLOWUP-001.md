# LLP-PHASEC-C0-FOLLOWUP-001 — Verify API Route Through Caddy Without DNS

**Status:** Draft for Lucas approval. **NOT AUTHORIZED TO RUN.**  
**Project:** `language-learning-platform`  
**Repository:** `lucasdeholanda/language-learning-platform`  
**Branch:** `design/v0-plan-revision-2`  
**Related task:** `handoff/LLP-PHASEC-C0-READONLY-001.md`  
**Related result:** `LLP-PHASEC-C0-READONLY-001-RESULT` (PARTIAL; API health GET failed with curl exit 6 because WSL could not resolve `api.localhost`)  
**Runner:** Claude (runner only)  
**Execution mode:** One bounded, read-only route verification.  
**Approval state:** Lucas has approved drafting/publishing this task only. A separate explicit approval is required before execution.

---

## 1. Objective

Verify whether the existing Caddy proxy forwards the API health request to the existing local API placeholder, without relying on DNS resolution of `api.localhost`.

The previous C0 attempt failed before establishing an HTTP connection because WSL could not resolve `api.localhost`. This follow-up uses Windows `curl.exe` with curl's `--resolve` option to connect to `127.0.0.1:8201` while retaining `api.localhost` as the URL hostname and HTTP Host header. This tests the published loopback route and Caddy virtual-host selection without changing DNS or configuration.

**Expected result:** either:
- PASS: HTTP 200 and the expected placeholder JSON response; or
- FAIL/PARTIAL/BLOCKED: a precise result showing the observed HTTP response, connection failure, or unmet precondition.

This task does not test PowerSync, JWKS, authentication, synchronization, or any other route.

## 2. Authority and strict scope

This task is not authorized to run until Lucas explicitly approves this exact published file.

Even after approval, authority is limited to:
1. Read-only inspection of the two existing Docker containers' status/health metadata.
2. Read-only inspection of the Windows listener on port 8201.
3. Checking whether Windows `curl.exe` is available and recording its version.
4. Exactly one HTTP GET to `http://api.localhost:8201/health`, using `--resolve` to pin the connection to `127.0.0.1`.

### Explicitly prohibited

- No service/container start, stop, restart, recreate, pause, unpause, pull, build, or removal.
- No Docker Compose lifecycle commands.
- No container shell/exec commands.
- No PowerSync endpoint, API, SDK, WebSocket, or `connect()` access.
- No request to JWKS, `sync.localhost`, PowerSync health/probe endpoints, or any API path other than `/health`.
- No DNS, hosts-file, proxy, firewall, port, routing, or Caddy configuration changes.
- No environment-file or credential reads.
- No file, database, volume, network, browser-data, or repository changes.
- No Git commands or operations.
- No installs, downloads, retries, alternate clients, or troubleshooting.
- No logs, polling, repeated requests, or waiting for new activity.

If any check fails or a precondition is not met, record it and stop. Do not try a different method.

## 3. Preflight — existing Docker state (WSL Ubuntu)

Use the same existing WSL Ubuntu environment used for C0. Do not change the checkout, branch, or working files. This task does not require a repository working directory.

Record:

```bash
docker --version
docker compose version
```

If Docker is unavailable, stop and report BLOCKED. Do not install or repair it.

List the two existing project containers:

```bash
docker ps -a \
  --filter label=com.docker.compose.project=language-learning-platform-local \
  --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}'
```

Identify the API container (image `node:26.15.1-bookworm-slim`) and proxy container (image `caddy:2.11.9-alpine`) from the actual output. Do not assume IDs are unchanged from C0.

For each of those exact IDs, run:

```bash
docker inspect --format \
'{{.Name}} image={{.Config.Image}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} restart_count={{.RestartCount}}' \
<EXACT_CONTAINER_ID>
```

Replace the placeholder with the exact ID from the immediately preceding `docker ps` output. Never execute the literal placeholder.

### Container preconditions

Proceed only if all are true:
- Exactly one expected API container is identified.
- Exactly one expected proxy container is identified.
- Both containers are currently `running`.
- API health is `healthy`.
- Proxy health is `none` (the C0 inventory recorded no proxy healthcheck).

If any condition is false, stop before making the HTTP request. Report the exact observation. Do not start, restart, or otherwise change a container.

Unexpected duplicate/missing containers or unexpected image tags are a stop condition.

## 4. Windows loopback listener precondition

In Windows PowerShell, run:

```powershell
Get-NetTCPConnection -State Listen -LocalPort 8201 -ErrorAction SilentlyContinue |
    Select-Object LocalAddress, LocalPort, OwningProcess
```

Proceed only if the output contains exactly one listener with:
- `LocalAddress` = `127.0.0.1`
- `LocalPort` = `8201`

If there is no listener, more than one listener, or a different local address, stop before the HTTP request and report the actual output. Do not identify, terminate, or modify the owning process.

## 5. Windows curl availability

In the same Windows PowerShell session, run:

```powershell
Get-Command curl.exe -ErrorAction SilentlyContinue |
    Select-Object Name, Source
```

If `curl.exe` is not found, stop and report BLOCKED. Do not use PowerShell's `curl` alias, `Invoke-WebRequest`, WSL curl, a browser, or another client as a substitute.

If found, record its version:

```powershell
& curl.exe --version
$versionExit = $LASTEXITCODE
"curl.exe --version exit code: $versionExit"
```

If the version command fails, stop. Do not install or replace curl.

## 6. The single authorized HTTP request

Run this only after all preconditions in Sections 3–5 pass.

Execute exactly one request from Windows PowerShell:

```powershell
& curl.exe --noproxy "*" --silent --show-error --include --connect-timeout 3 --max-time 5 --resolve "api.localhost:8201:127.0.0.1" "http://api.localhost:8201/health"
$requestExit = $LASTEXITCODE
"HTTP request curl.exe exit code: $requestExit"
```

Important properties:
- `--resolve "api.localhost:8201:127.0.0.1"` pins this hostname/port to the Windows loopback address for this request only.
- The URL hostname remains `api.localhost`, so the HTTP Host header remains `api.localhost` and Caddy can select the configured virtual host.
- `--noproxy "*"` prevents an environment-configured HTTP proxy from diverting this local request.
- No DNS/hosts-file setting is changed.
- No redirect is followed.
- The command does not use `--fail`, so an HTTP error response is still captured as an HTTP response; record its status and body separately from curl's process exit code.

Expected response based on the C0-observed placeholder implementation:
- HTTP status: `200`
- JSON identifies `role` as `local-placeholder`
- JSON identifies `productApiImplemented` as `false`

Record the complete status line and response body only if no secret or personal data appears. If unexpected secret/personal data appears, do not reproduce it; report that the response was withheld and stop.

### No retries

Regardless of outcome:
- Do not retry.
- Do not try `127.0.0.1` as the URL hostname.
- Do not use `Host:` header overrides or a different curl option.
- Do not switch to WSL curl, a browser, PowerShell web cmdlets, or another tool.
- Do not query any other route.

## 7. Stop conditions

Stop immediately without the HTTP request if:
- Docker is unavailable.
- The API or proxy container is missing, duplicated, stopped, unhealthy (API), or has an unexpected image.
- Proxy reports a healthcheck state other than `none`.
- The Windows port 8201 listener is missing, duplicated, or not bound exactly to `127.0.0.1`.
- Windows `curl.exe` is unavailable or its version command fails.
- Any check requires elevated permissions, installation, configuration changes, service changes, or a different method.

After the single HTTP request, stop regardless of its result. A nonzero curl exit code, non-200 HTTP status, malformed/unexpected response, or timeout is a recorded failure, not permission to investigate further.

## 8. Required report

Return facts only in this format:

```text
LLP-PHASEC-C0-FOLLOWUP-001-RESULT

Status: PASS / FAIL / PARTIAL / BLOCKED
Execution mode: READ-ONLY
Docker services changed: NONE
Files/configuration changed: NONE
Database/volume/network changes: NONE
Installations/downloads: NONE
Git operations: NONE
DNS/hosts/proxy/firewall changes: NONE
PowerSync API/SDK connection: NONE
PowerSync connect() calls: NONE
HTTP requests: 0 or 1

1. Docker and Compose versions (with exit codes)
2. API container identity, image, state, health and restart count
3. Proxy container identity, image, state, health and restart count
4. Windows port 8201 listener output
5. Windows curl.exe availability and version (with exit codes)
6. Whether all preconditions passed
7. Single HTTP request:
   - Exact command
   - curl.exe process exit code
   - HTTP status line/status code, if received
   - Response body or reason withheld
   - Timeout/connection/DNS error, if any
8. Stop conditions, skipped checks, errors and deviations
9. Exact commands executed and exit codes

Do not claim the route passed unless the single request returned HTTP 200 with the expected placeholder JSON. Do not infer anything about JWKS, authentication, PowerSync, or synchronization.
```

## 9. Interpretation

- **PASS:** all preconditions passed and the one request returned HTTP 200 with the expected placeholder JSON. This verifies the Windows loopback-to-Caddy-to-API health route at the time of the test.
- **FAIL:** the request was made but returned a nonzero curl exit code, non-200 HTTP status, or unexpected response.
- **PARTIAL:** only some safe inventory checks completed, or the request was intentionally skipped due to an unmet precondition after useful observations were obtained.
- **BLOCKED:** the task could not safely begin or required a prohibited action.

Even a PASS does not verify the JWKS endpoint, authentication, PowerSync connectivity, Sync Stream correctness, replication publications, or any synchronization behavior.

## 10. Completion

Claude reports the result and remains idle. GPT will incorporate the evidence into the Phase C readiness assessment.

**This task does not authorize C1, API implementation, JWKS implementation, database publication changes, PowerSync connection, installations, service changes, Git operations, or synchronization tests.**

---

## Approval

**Await Lucas's explicit approval of this exact file before execution.**
