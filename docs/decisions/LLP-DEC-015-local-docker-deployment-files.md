# LLP-DEC-015 — Local Docker Deployment Scaffold

Date: 22/12/2026  
Approver: Lucas  
Status: **Approved for repository file authoring only; runtime execution remains unapproved**  
Related: LLP-DEC-011, LLP-DEC-013, LLP-DEC-014, LLP-POWERSYNC-ACCEPT-001, LLP-HOST-005, V0-006, V0-008, V0-029

## Decision

Lucas relayed **“Approve files only”** for LLP-HOST-005. This authorizes ChatGPT to author and push the local Docker deployment files to \`design/v0-plan-revision-2\`.

The approved direction is a provider-neutral Compose scaffold first for Windows + Docker Desktop + WSL2, later reusable with Docker Engine on Linux. Only Caddy publishes a host port, hard-bound to \`127.0.0.1\`. PostgreSQL, PowerSync and API publish no host ports. No credentials or runtime data belong in Git.

## Scope approved

One Compose deployment with PostgreSQL 18, PowerSync Service, temporary API placeholder and Caddy; separate source and bucket databases; named volumes; environment configuration and local .env generation; synthetic test table/Sync Stream; Bash backup/restore/health scripts; operations docs and runner handoff.

## Explicit non-authorization

Does not authorize .env creation/credentials; image pulls/inspection; any Docker command; volumes/networks/databases/containers; service start/stop/restart/delete; LLP-POWERSYNC-LOCAL-001 Phase B or LOCAL-002 Phase C; browser tests; software installs; LAN/firewall/router/port-forwarding/tunnel/Tailscale/internet exposure; CI/Actions/PR/merge/deployment/cloud/billing; real learner data.

Each execution task requires a new explicit Lucas approval with exact commands, paths, versions, side effects and stop conditions. File approval is not runtime approval.

## Technical constraints

1. Only proxy publishes a port; binding is fixed to 127.0.0.1.
2. No secrets, keys, .env or dumps committed.
3. Explicit release tags, not latest; digest locking remains open pending approved image inspection.
4. No provider-specific DB or hosting service.
5. API is health-only placeholder, not product API.
6. Test table/stream is fixture, not product contract.
7. Production restart, backup retention, remote access and deployment remain undecided.

## Open items

V0-008 API/JWKS issuer; OQ-013 sync protocol; OQ-014 privacy; key rotation; image digest locking; backup encryption/off-machine retention/restore acceptance; production restart policy and V0-029 hosting/deployment.

## Consequences

Local-only provider-neutral scaffold is now in the repository, not executed. LLP-DEC-013/014 remain in force; Phase B/C gates are unchanged.
