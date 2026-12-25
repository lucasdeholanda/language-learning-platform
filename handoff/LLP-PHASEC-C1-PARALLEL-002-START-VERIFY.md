# LLP-PHASEC-C1-PARALLEL-002 — Start and verify existing local containers

**Status:** CONDITIONAL START AUTHORIZATION — WAIT FOR LUCAS TO START DOCKER DESKTOP  
**Repository:** lucasdeholanda/language-learning-platform  
**Target branch:** design/v0-plan-revision-2  
**Execution host:** Windows PowerShell 5.1 (not WSL; Docker CLI is unavailable in the current WSL configuration)  
**Purpose:** Start the four already-existing local Compose containers in dependency order and verify their runtime health.

## Summary for Lucas

Docker Desktop must be started manually by Lucas; Claude must not launch or control Docker Desktop.
After the Linux engine is reachable, this task starts only the existing PostgreSQL, API, PowerSync, and proxy containers.
It uses `docker compose start` only; it must not create, rebuild, recreate, pull, or replace containers.
No database, publication, replication slot, WAL setting, volume, configuration, secret, or repository content may be changed.

## 1. Authorization and preconditions

This task authorizes the narrowly scoped container-start operation below, but only after Lucas has manually started Docker Desktop and explicitly told Claude that Docker Desktop is ready.

- Do not start Docker Desktop, switch Docker contexts, enable WSL integration, or change Windows/WSL settings.
- Execute from Windows PowerShell 5.1, using the existing Windows checkout:
  `C:\Users\lucas\Documents\Projects\language-learning-platform`.
- Do not use WSL for Docker commands. WSL previously reported that `docker` was not found because Docker Desktop WSL integration is not enabled.
- Do not fetch, pull, checkout, switch branches, reset, stash, clean, or otherwise change Git state.
- Preserve all pre-existing tracked/untracked changes. The known line-ending-only status entries are not permission to normalize or clean files.
- If the repo path is unavailable, the branch is not exactly `design/v0-plan-revision-2`, or Docker Desktop's Linux engine is not reachable, stop.
- If any expected Compose container is absent or duplicated, stop. Do not create a replacement.
- Existing container states may be `running`, `exited`, or `created`. A running container with a required health check must already be healthy or still be in its normal `starting` phase. Any other state is a stop condition.
- Do not retry a failed Docker command. Health polling described below is a bounded wait, not a retry of the start command.

## 2. Exact execution commands

Run the following as one PowerShell 5.1 session. Capture output and exit codes. Do not save the commands or output to repository files.

### Command 1 — verify checkout and branch

```powershell
$ErrorActionPreference = 'Stop'
Set-Location 'C:\Users\lucas\Documents\Projects\language-learning-platform'

Write-Output '=== REPOSITORY ==='
$root = (& git rev-parse --show-toplevel)
if ($LASTEXITCODE -ne 0) { throw 'git rev-parse failed; stop.' }
$branch = (& git branch --show-current)
if ($LASTEXITCODE -ne 0) { throw 'git branch failed; stop.' }
$head = (& git rev-parse HEAD)
if ($LASTEXITCODE -ne 0) { throw 'git rev-parse HEAD failed; stop.' }
$status = (& git status --short)
if ($LASTEXITCODE -ne 0) { throw 'git status failed; stop.' }

Write-Output "root=$root"
Write-Output "branch=$branch"
Write-Output "head=$head"
Write-Output 'git_status_begin'
$status
Write-Output 'git_status_end'

if ((Split-Path -Leaf $root) -ne 'language-learning-platform') {
  throw 'Unexpected repository root; stop.'
}
if ($branch -ne 'design/v0-plan-revision-2') {
  throw 'Wrong branch; stop without changing Git state.'
}
```

A different local HEAD from the remote is not by itself a stop condition. Report it exactly. Do not advance the checkout.

### Command 2 — verify Docker Desktop's Linux engine

Run only after Lucas confirms Docker Desktop is ready.

```powershell
Write-Output '=== DOCKER ENGINE ==='
& docker version
if ($LASTEXITCODE -ne 0) { throw 'Docker client/server is not reachable; stop.' }

$osType = (& docker info --format '{{.OSType}}')
if ($LASTEXITCODE -ne 0) { throw 'Docker engine info failed; stop.' }
Write-Output "docker_ostype=$osType"
if ($osType.Trim() -ne 'linux') {
  throw 'The expected Linux Docker engine is not active; stop. Do not switch contexts.'
}
```

Do not run `docker context use`, `docker login`, `docker system`, or any Docker Desktop settings command.

### Command 3 — confirm all four existing Compose containers are present

```powershell
$compose = @('-f', 'infra/local/compose.yaml')
$services = @('postgres', 'api', 'powersync', 'proxy')
$containerIds = @{}

foreach ($service in $services) {
  $ids = @(& docker compose @compose ps --all --quiet $service)
  if ($LASTEXITCODE -ne 0) { throw "Compose lookup failed for $service; stop." }
  $ids = @($ids | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
  if ($ids.Count -ne 1) {
    throw "Expected exactly one existing container for $service; found $($ids.Count). Stop; do not create one."
  }
  $containerIds[$service] = $ids[0].Trim()
  Write-Output "$service container_id=$($containerIds[$service])"
}
```

This is a lookup only. If any container is missing, do not use `up`, `create`, `run`, or `pull` to compensate.

### Command 4 — define bounded start/health helper

```powershell
function Start-ExistingComposeService {
  param(
    [Parameter(Mandatory=$true)][string]$Service,
    [Parameter(Mandatory=$true)][int]$TimeoutSeconds,
    [Parameter(Mandatory=$true)][bool]$RequireHealth
  )

  $id = $containerIds[$Service]
  $state = (& docker inspect --format '{{.State.Status}}' $id)
  if ($LASTEXITCODE -ne 0) { throw "Cannot inspect existing $Service container; stop." }
  $state = $state.Trim()

  if ($state -eq 'running') {
    if ($RequireHealth) {
      $health = (& docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' $id)
      if ($LASTEXITCODE -ne 0) { throw "Cannot inspect $Service health; stop." }
      $health = $health.Trim()
      if ($health -eq 'unhealthy' -or $health -eq 'none') {
        throw "$Service is running but not healthy; do not restart it. Stop and report."
      }
      if ($health -ne 'healthy' -and $health -ne 'starting') {
        throw "Unexpected $Service health state '$health'; stop."
      }
    }
    Write-Output "$Service already running; no start command issued."
  }
  elseif ($state -eq 'exited' -or $state -eq 'created') {
    Write-Output "Starting existing $Service container only."
    & docker compose @compose start $Service
    if ($LASTEXITCODE -ne 0) { throw "docker compose start $Service failed; stop. Do not retry." }
  }
  else {
    throw "$Service has unexpected container state '$state'; stop without changing it."
  }

  if ($RequireHealth) {
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
    while ([DateTime]::UtcNow -lt $deadline) {
      $stateNow = (& docker inspect --format '{{.State.Status}}' $id)
      if ($LASTEXITCODE -ne 0) { throw "Cannot read $Service state while waiting; stop." }
      $healthNow = (& docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' $id)
      if ($LASTEXITCODE -ne 0) { throw "Cannot read $Service health while waiting; stop." }

      $stateNow = $stateNow.Trim()
      $healthNow = $healthNow.Trim()
      if ($stateNow -ne 'running') {
        throw "$Service left running state ('$stateNow'); stop and report."
      }
      if ($healthNow -eq 'healthy') {
        Write-Output "$Service health=healthy"
        return
      }
      if ($healthNow -eq 'unhealthy' -or $healthNow -eq 'none') {
        throw "$Service health became '$healthNow'; stop and report. Do not restart."
      }
      if ($healthNow -ne 'starting') {
        throw "$Service entered unexpected health state '$healthNow'; stop."
      }
      Start-Sleep -Seconds 5
    }
    throw "$Service did not become healthy within $TimeoutSeconds seconds; stop and report. Do not restart."
  }
  else {
    $finalState = (& docker inspect --format '{{.State.Status}}' $id)
    if ($LASTEXITCODE -ne 0) { throw "Cannot verify $Service state; stop." }
    if ($finalState.Trim() -ne 'running') {
      throw "$Service is not running after start; stop and report."
    }
    Write-Output "$Service state=running (Compose defines no healthcheck for this service)."
  }
}
```

### Command 5 — start in dependency order and verify

```powershell
Start-ExistingComposeService -Service 'postgres' -TimeoutSeconds 120 -RequireHealth $true
Start-ExistingComposeService -Service 'api' -TimeoutSeconds 90 -RequireHealth $true
Start-ExistingComposeService -Service 'powersync' -TimeoutSeconds 240 -RequireHealth $true
Start-ExistingComposeService -Service 'proxy' -TimeoutSeconds 30 -RequireHealth $false
```

Order is intentional: PostgreSQL first; API and PowerSync after PostgreSQL; proxy last. The PowerSync service has a health check and must become healthy. If it fails, stop immediately and report; do not start the proxy afterward and do not attempt to fix its configuration.

### Command 6 — final read-only verification

```powershell
Write-Output '=== FINAL COMPOSE STATUS ==='
& docker compose @compose ps --all
if ($LASTEXITCODE -ne 0) { throw 'Final Compose status failed.' }

Write-Output '=== FINAL CONTAINER STATES ==='
foreach ($service in $services) {
  $id = $containerIds[$service]
  $state = (& docker inspect --format '{{.State.Status}}' $id)
  if ($LASTEXITCODE -ne 0) { throw "Final state inspection failed for $service." }
  $health = (& docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}no-healthcheck{{end}}' $id)
  if ($LASTEXITCODE -ne 0) { throw "Final health inspection failed for $service." }
  Write-Output "$service state=$($state.Trim()) health=$($health.Trim())"
  if ($state.Trim() -ne 'running') { throw "$service is not running at final verification." }
  if ($service -ne 'proxy' -and $health.Trim() -ne 'healthy') {
    throw "$service is not healthy at final verification."
  }
}

Write-Output '=== PROXY LOOPBACK PORT ==='
$proxyPort = (& docker compose @compose port proxy 80)
if ($LASTEXITCODE -ne 0) { throw 'Could not read proxy port mapping.' }
Write-Output $proxyPort
if ($proxyPort -notmatch '^127\.0\.0\.1:') {
  throw 'Proxy is not bound to loopback as expected; stop and report. Do not change the binding.'
}
```

The proxy has no Compose health check; its required verification is container state `running` plus the loopback-only published port mapping. Do not make HTTP requests or infer product readiness from container startup.

## 3. Strict prohibitions

Only Commands 1–6 are authorized. In particular, do not:

- Start, stop, restart, quit, or reconfigure Docker Desktop; Lucas handles Desktop startup.
- Use `docker compose up`, `down`, `restart`, `stop`, `rm`, `build`, `pull`, `create`, or `run`.
- Use `docker start` directly, recreate or replace any container, or create networks/volumes.
- Inspect container environment variables, command arguments, mounts, logs, secrets, credentials, tokens, passwords, connection strings, or PowerSync configuration.
- Execute SQL or access application rows/payloads.
- Inspect, create, alter, or drop publications or replication slots; change WAL settings or retention.
- Modify volumes, database data, configuration, `.env`, Compose files, tracked/untracked repository files, or Git state.
- Install packages, download images, make network requests, run CI, deploy, or build the application.
- Attempt a fix or a second start if any service fails health verification.

The only permitted state change is starting an already-existing stopped container with the exact `docker compose start <service>` command in Command 5. Running healthy containers are left running and are not restarted.

## 4. Required result format

Return:

```text
LLP-PHASEC-C1-PARALLEL-002-RESULT

Status: PASS / PARTIAL / BLOCKED

1. Confirmation Lucas started Docker Desktop; Docker client/server version and Linux engine availability.
2. Repository root, branch, local HEAD, and git status.
3. Existing container IDs for postgres, api, powersync, proxy.
4. Per-service initial state and health.
5. Exact start commands issued (or skipped because already running).
6. Per-service final state and health; proxy loopback port mapping.
7. Any failure, timeout, or stop condition.
8. Confirmation no container was created/recreated/pulled/built/removed; no database, volume, publication, slot, WAL, config, secret, or repository change; no SQL, application-row, payload, or log access.
```

Do not include environment values, credentials, tokens, passwords, connection strings, or secret-bearing output.

## 5. Stop conditions and boundary

Stop immediately on any failed command, missing/duplicate container, unexpected state, unhealthy service, timeout, non-loopback proxy binding, or evidence that a command would create or replace a resource. Do not troubleshoot or repair.

Starting the four containers does not establish that authenticated sync works or that the PowerSync issuer requirement is satisfied. It does not authorize any follow-up database inspection or mutation. Once this task passes, resume the separate read-only table-allowlist inventory task; that inventory still requires its own execution and must not change publication membership, slots, or WAL settings.

**This handoff authorizes only the bounded start of the four existing containers after Lucas has started Docker Desktop. It authorizes no other operational change.**
