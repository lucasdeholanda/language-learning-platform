# MacBook M1 as a private-beta host

**Date:** 2026-12-25  
**Applies to:** `design/v0-plan-revision-2`, baseline `0b06758` (as supplied for this assessment)  
**Status:** Design assessment only. No infrastructure or application changes are authorized by this document.

## Decision summary

A MacBook M1 with 8 GB unified memory can plausibly host a very small private beta for a few invited users. It is not a dependable always-on production host. Keep the application and deployment Linux-portable; use the Mac only as a temporary ARM64 host. Do not create an ARM-specific application architecture.

The strongest constraints are operational, not CPU architecture: the Mac sleeps, home power/network can fail, 8 GB is tight once macOS and Docker's Linux VM are included, and the home-hosting setup has no redundancy. The beta must tolerate downtime and have tested off-device backups.

## 1. ARM64 image compatibility

The relevant upstream images publish ARM64 variants:

| Component | ARM64 assessment | Notes |
|---|---|---|
| PostgreSQL 18.7 | Supported | The official `postgres:18.7` image publishes `linux/arm64`. Keep the same PostgreSQL major version across the Mac and later Linux VPS. |
| PowerSync Service | Supported | The official `journeyapps/powersync-service` image publishes both `linux/amd64` and `linux/arm64`. Verify the exact tag used by this project, rather than relying on `latest`. |
| Caddy | Supported | Official Caddy images publish ARM64 variants. |
| Node.js | Supported | Official Node images publish ARM64 variants. Native npm dependencies still need to support Linux ARM64 if built inside Linux containers. |

Sources:
- PostgreSQL official image architecture list: https://github.com/docker-library/official-images/blob/master/library/postgres
- PowerSync image and architecture list: https://hub.docker.com/r/journeyapps/powersync-service
- Caddy official image: https://hub.docker.com/_/caddy
- Node official image: https://hub.docker.com/_/node

The existing PowerSync container version is reported as `1.32.2-next`. The Docker Hub listing confirms ARM64 for the image family, but this assessment did not inspect the exact manifest digest for that historical tag. Before adopting it on the M1, run a read-only manifest/platform check for the exact pinned tag. If it has no ARM64 manifest, select a compatible published ARM64 tag only after checking application compatibility; do not silently fall back to amd64 emulation.

Use multi-platform image tags and avoid `platform: linux/amd64` overrides. Do not build app images on the Mac in a way that bakes in architecture-specific native artifacts. Build inside the target container platform or use a multi-stage Docker build.

## 2. Memory fit: 8 GB is workable but tight

PowerSync's self-hosting deployment guidance describes a minimal development setup with one unified PowerSync service at 1 vCPU / 512 MiB, plus a storage database. That is a development baseline, not a complete 8 GB Mac sizing guarantee. PostgreSQL source data and PowerSync bucket storage can be hosted by PostgreSQL; use separate databases/roles as required by the configuration, not separate heavyweight database servers unless necessary.

A reasonable initial budget is:

- macOS, background services and filesystem cache: reserve roughly 2–3 GB;
- Docker Desktop Linux VM: cap initially around 3–4 GB, then measure;
- PostgreSQL: start with conservative memory settings and a small connection limit;
- PowerSync: start near its documented development footprint and observe;
- Node API and Caddy: generally modest for a few users, but measure actual process/container use.

These are planning envelopes, not measured consumption. The services share the Docker VM budget, and PostgreSQL cache, PowerSync replication, builds, browser tabs and other Mac applications compete for memory. Do not run development builds, heavy IDE workloads and the beta server concurrently if memory pressure becomes noticeable. Disable optional dashboards and auxiliary services that are not needed by the beta.

**Acceptance test:** run the full stack on the M1 under realistic sync activity, inspect Docker/container memory and macOS memory pressure, and keep a meaningful reserve. If the machine repeatedly swaps heavily or the service is killed under modest load, reduce optional components or move hosting; do not compensate by assigning nearly all 8 GB to Docker.

PowerSync deployment sizing reference: https://docs.powersync.com/maintenance-ops/self-hosting/deployment-architecture

## 3. Remote access options

Do not expose PostgreSQL, PowerSync administration endpoints, Docker, or the Mac's remote-management services directly to the internet. Publish only the application entry point, and keep internal services on the Compose network.

### Option A — Tailscale private access

Invite each tester into a private tailnet (or use device sharing where appropriate) and expose the application privately with Tailscale Serve. This is the safest/simple first option if every tester can install Tailscale on the device they use. It avoids public ingress and router port forwarding, but adds a client-installation and account/onboarding requirement.

Tailscale distinguishes private Serve access from public Funnel access: https://tailscale.com/docs/reference/funnel-vs-sharing

### Option B — Cloudflare Tunnel to a public hostname

A Cloudflare Tunnel can connect an outbound tunnel from the Mac without opening inbound router ports. It is more convenient for testers because they use an ordinary browser URL. The application must still enforce its own authentication and authorization. Treat the hostname as public; do not rely on URL secrecy. Keep the origin bound to localhost or the private Docker network and verify that no direct public route reaches it.

Cloudflare's origin guidance: https://developers.cloudflare.com/cloudflare-one/faq/cloudflare-tunnels-faq/

### Option C — Tailscale Funnel

Funnel makes a local service publicly reachable through a Tailscale URL. Anyone with the URL can reach the exposed service, so it is less suitable than private Serve for a private beta unless the app's authentication is already sound. It has platform and port limitations.

Funnel documentation: https://tailscale.com/docs/features/tailscale-funnel

**Recommendation:** start with Tailscale private access if testers accept installing it. If browser-only access is a hard requirement, use Cloudflare Tunnel with application authentication, rate limiting and careful origin binding. Lucas must choose this because it determines who can reach the beta and what third-party network service is involved.

## 4. Sleep, uptime, and backups

A MacBook is not an always-on server. Sleep, lid-close behavior, macOS updates/restarts, battery depletion, Wi-Fi/router restarts and household power loss interrupt access and sync. When it is offline, clients may continue using their local PowerSync SQLite data where the app supports offline operation, but they cannot sync until the server returns. Do not promise continuous availability or real-time collaboration while the host is asleep.

For a private beta:
- Keep the Mac on reliable power and network; configure sleep behavior deliberately, with thermal and battery health in mind.
- Expect planned and unplanned downtime. A desktop-class always-on host or VPS is better if availability becomes important.
- Back up PostgreSQL off the Mac on a schedule, retain multiple generations, and periodically perform a restore test on a separate database.
- Back up application configuration and secrets securely, separately from database data.
- Do not treat a Docker volume, a local dump, or a PowerSync client cache as a backup.
- Decide how much data loss (RPO) and downtime (RTO) Lucas is willing to accept. For a few friends, a daily backup may be an acceptable starting point only if losing up to a day's changes is acceptable.

PowerSync's development deployment guidance explicitly notes that its minimal setup has no redundancy; loss of bucket storage can require re-replication and clients downloading their data again. The source PostgreSQL database remains the authoritative application data store and must have its own recoverable backup.

## 5. Keep migration to a VPS boring

Make these design choices now:

1. Keep one Compose deployment definition for Linux and macOS Docker Desktop. Use environment variables and an untracked `.env`; commit only a safe `.env.example`.
2. Pin image versions (and preferably digests for release deployments); do not use floating `latest` tags.
3. Keep PostgreSQL as the source of truth. Use migrations committed to the repository; never rely on manual schema changes on the Mac.
4. Persist database data in named volumes, but make backups independent of those volumes.
5. Keep all service-to-service URLs on Compose DNS names. Do not hard-code host paths, Mac IPs, or `host.docker.internal` into application logic.
6. Keep secrets, domains, TLS/tunnel configuration and deployment-specific values outside the application code.
7. Bind only the public edge to the host. Keep PostgreSQL and PowerSync internal.
8. Use the same PostgreSQL major version and compatible PowerSync version when moving. Test a dump/restore migration rather than copying a live data directory between architectures.
9. Make the deployment stateless apart from explicitly documented persistent data. Recreate containers from images/config; restore data from backup.
10. Document a cutover: stop writes or put the app in maintenance mode, take a final consistent backup, restore to the VPS, update the public endpoint, verify login/sync, then retire the Mac host.

ARM64 on the Mac does not prevent moving to amd64 Linux later. PostgreSQL logical backups are portable across CPU architectures, subject to supported PostgreSQL-version compatibility. Do not copy raw PostgreSQL data directories between architectures or major versions as the migration mechanism.

## 6. Does this change the PowerSync JWT issuer blocker?

No. The issuer-validation limitation is a PowerSync authentication/configuration capability, not a CPU, operating-system, hosting, or network-topology limitation. Moving PowerSync from the current Docker host to an M1 does not make it validate the issuer claim. Moving later to an amd64 VPS does not fix it either.

The Mac-hosting decision therefore does not unblock C1-B. Keep the existing decision unchanged: strict authentication remains required; do not weaken validation just to make the beta work; no vendor post has been authorized or sent.

V0-008 OQ-013B's alternative transport options remain an architectural choice independent of ARM64 hosting. If an alternative transport means the application API authenticates requests itself and PowerSync is not exposed as the client-facing authentication boundary, it may provide a route around the missing native issuer check—but only if the resulting design still validates issuer, audience, signature, expiry and intended subject/tenant on the trusted server side, and prevents clients from bypassing those checks. It also adds custom synchronization/authorization work and could reduce the benefit of adopting PowerSync. Do not choose it merely to accommodate the Mac. The correct next step is to evaluate OQ-013B against the strict-auth requirement separately.

PowerSync auth documentation: https://docs.powersync.com/configuration/auth/overview

## 7. Options and Lucas decisions

| Option | Advantages | Costs / limitations |
|---|---|---|
| M1 + Tailscale private beta | No VPS bill; private access; ARM64 images exist; portable Compose | Tester installs Tailscale; sleep/network downtime; 8 GB is tight |
| M1 + Cloudflare Tunnel | Ordinary browser URL; no inbound router port | Public-facing app; third-party tunnel dependency; app auth must be correct; host still sleeps |
| Low-cost Linux VPS | Better uptime; stable public endpoint; conventional production target | Likely exceeds R$5–15/month for a comfortable managed setup; requires ops/backup discipline; actual current prices need checking |
| Free-tier/very-low-cost hosted services | Potentially fit a strict budget | Limits, sleep/quotas, changing free-tier terms, and multi-service complexity can undermine reliability |

**Recommended path:** use the M1 only for a small, explicitly low-availability private beta, preferably with Tailscale private access. Keep the current service boundaries and Compose portability. Do not optimize the architecture around the 8 GB constraint until a measured test proves it necessary. When the beta needs dependable availability, move to a Linux VPS or managed hosting rather than trying to turn a laptop into production infrastructure.

Lucas decisions required before any deployment change:
- Whether testers may install Tailscale, or whether browser-only public access is required.
- Whether occasional downtime and a daily-backup recovery point are acceptable.
- Whether the beta may contain real personal learning data, or should use test data until access control, backups and restore are verified.
- Whether the R$5–15/month ceiling is strict, knowing it may constrain the reliability and resources of later hosting.

## 8. Proposed next step (not executed)

A read-only ARM64 readiness check on the M1: inspect exact image manifests for the pinned versions, Docker Desktop VM memory allocation, Compose service/resource definitions, and current PowerSync storage/auth configuration. Then run a small-load memory/sync test and a backup-restore drill. No public tunnel, router change, image upgrade, database setting change, or vendor contact is part of that check.
