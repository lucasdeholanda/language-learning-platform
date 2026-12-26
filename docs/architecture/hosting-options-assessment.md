# Hosting Options Assessment — V0-029

Status: **Historical hosting research; original PowerSync shortlist superseded for the private beta by LLP-DEC-018.** The beta host selection is approved as MacBook M1 + application-owned Node/Fastify sync API + PostgreSQL; operational defaults remain pending.
Date checked: 22/12/2026
Related: V0-025, V0-026, V0-029; OQ-014, OQ-016, OQ-018; LLP-DEC-010–014
Selected private-beta stack: React + TypeScript + Vite PWA; application-owned Node.js 26 + Fastify sync API; PostgreSQL 18.x. PowerSync is not part of the selected beta stack. Cloudflare Workers/D1 remains a later option.

## 1. Executive finding

A genuinely free, dependable hosted stack for the complete selected architecture is not established by the providers reviewed.

The frontend is easy to host for free as static assets. The hard part is the always-available Node/Fastify API, PowerSync Service, durable PostgreSQL, backups, monitoring and privacy-safe operations. Free tiers commonly sleep, pause, expire, restrict compute or lack operational guarantees.

For a Brazil-first pilot, prioritize a São Paulo region for the API and database if pricing and the privacy/legal review permit it. A static CDN can serve the PWA globally, but that does not remove API/database round-trip latency.

**Do not create accounts or provision resources from this assessment.** V0-029 requires Lucas to choose the provider, region, operational owner and cost cap. OQ-014 must be resolved before personal learner data is stored or synchronized.

## 2. Requirements and workload shape

The selected design needs:
- Static PWA assets and immutable content delivery.
- An always-on Node.js 26 / Fastify API.
- A PowerSync Service compatible with the selected PowerSync Web client and PostgreSQL source.
- PostgreSQL 18.x with durable storage, backup and tested restore.
- TLS, secrets management, server-side authorization and private service-to-service networking.
- Separate environments for evaluation/staging and any later pilot.
- Manual, documented deployments and rollback; CI/CD is not authorized.
- A region and processor arrangement that pass OQ-014 privacy/legal review.

Traffic is expected to be small initially, but low request volume does not eliminate minimum memory, availability, backup or security needs. PowerSync and PostgreSQL are persistent services; a short-lived serverless function is not a drop-in replacement for the selected topology.

## 3. Options compared

Prices are USD, before tax, exchange fees, domain registration, backups beyond included allowances, excess transfer and other add-ons. They are indicative public prices checked on 22/12/2026; verify the final region-specific quote in the provider console before any purchase.

| Option | Fit for this stack | Indicative cost / limits | Main trade-off |
|---|---|---|---|
| Cloudflare Pages + separate backend | Excellent static PWA hosting; not the Node/Fastify + PowerSync host | Pages Free: 500 builds/month, 20,000 files/site, 25 MiB/file; static assets served globally | Free and fast frontend, but still needs a separate stateful backend and database |
| Fly.io in São Paulo (GRU) | Strongest managed app-platform fit among the reviewed options; supports app Machines and Managed Postgres in GRU | Shared machine examples: 512 MB about $4.39/mo; 1 GB about $8.78/mo. Managed Postgres Developer $4/mo, 256 MB and up to 5 GB storage; Developer DB pauses when idle. Volumes and egress extra | Regional placement and flexible scaling; several services add cost, small DB tier is constrained, usage billing needs alerts |
| Vultr Cloud Compute in São Paulo (GRU) | Strong fit for the exact Docker-based topology on one VM | Current third-party read of provider API lists 1 vCPU/1 GB at about $7.50/mo in GRU; 1 vCPU/2 GB about $15; 2 vCPU/4 GB about $30. Confirm in Vultr console | Lowest-complexity bill and local region, but unmanaged: Lucas/operator owns OS, firewall, Docker, PostgreSQL, backups, upgrades, monitoring and incident response |
| Render | Easy managed deployment, but poor region fit for Brazil-first use | Entry web service $7/mo; Postgres from $6/mo plus storage (example total $14.50/mo with 5 GB DB storage). Free services have limitations; free Postgres is time-limited | Low operational burden, but service/datastore regions currently listed are Oregon, Ohio, Virginia, Frankfurt and Singapore — no Brazil region |
| Neon Postgres + separate app host | Useful low-cost development/staging database candidate | Free: 1 GB/project, 100 CU-hours/project/month, 5 GB public transfer; compute scales to zero after 5 minutes; 6-hour restore history and one manual snapshot | Good for prototypes, not a durable production baseline; region, availability and data-transfer fit need separate confirmation |
| Supabase Free | Not recommended as the chosen stack's production database | Free: 500 MB database, shared 500 MB RAM, 5 GB egress; project pauses after a week of low activity; no automatic backups. Pro starts at $25/mo | Convenient managed platform, but changes the chosen backend/identity assumptions and free tier is not suitable for a dependable pilot |

### 3.1 Cloudflare Pages

Use it only for the static PWA if desired. The React/Vite build is compatible with static hosting. Do not move the selected Fastify API or PowerSync Service into Workers merely to stay free: Workers Free currently allows 100,000 requests/day but has a 10 ms CPU-time limit. That is a different runtime and requires a separate compatibility architecture, especially for the PowerSync Service. This is not a reason to change the approved Node/Fastify design.

### 3.2 Fly.io

Fly has both app regions and Managed Postgres in São Paulo (gru). It can host the API and PowerSync Service as separate Machines, with PostgreSQL managed separately. A rough illustrative baseline with two 512 MB Machines and Developer Postgres is about $12.78/month before storage, egress, backups beyond plan, and any extra resources. If both app services need 1 GB, the same rough arithmetic is about $21.56/month before add-ons.

These are arithmetic examples, not a sizing guarantee. PowerSync memory and database needs must be measured under the acceptance evaluation. The Developer Postgres tier has only 256 MB RAM and pauses when idle; do not assume it is suitable for a learner-facing pilot without load, recovery and availability review.

### 3.3 Vultr

A single São Paulo VM can run the existing Docker Compose topology (reverse proxy, API, PowerSync Service and PostgreSQL), which closely matches the local environment and keeps service-to-service traffic local.

The realistic trade-off is operational responsibility. A single VM is a single failure domain and does not provide managed database failover. Before real data, require encrypted/off-host backups, restore tests, firewall rules, SSH-key-only administration, OS/security updates, container image pinning, monitoring/alerting, disk-space alerts and a tested recovery procedure. A 1 GB VM is likely too constrained for the whole stack; 2 GB may also be tight. Treat 4 GB as a more credible initial sizing candidate to benchmark, not a confirmed requirement.

### 3.4 Render

Render is straightforward and provides managed services, but its current regions do not include Brazil. That places stateful services farther from the initial audience and may create cross-region data-transfer and privacy questions if the frontend, API and database are split. The free tier is not an appropriate foundation for dependable service. It remains a reasonable option only if operational simplicity outweighs Brazil-region latency and residency concerns.

### 3.5 Neon and Supabase

Both offer useful free PostgreSQL for prototypes. Neon Free has scale-to-zero after five minutes, 100 CU-hours/project/month, 1 GB storage and 5 GB public transfer; the short restore history is not equivalent to a production backup/recovery policy. Supabase Free pauses after low activity for a week and has no automatic backups. These are candidates for synthetic-data development only unless a paid plan and region/processor review meet the actual requirements.

## 4. Historical hosting shortlist — superseded for the private beta

The Fly.io/Vultr options below were assessed for the former PowerSync-based topology. They are not the selected beta host. LLP-DEC-018 selects the MacBook M1 as a temporary host for the own-sync API and PostgreSQL. Revisit a paid Brazil-region VPS if Mac downtime, memory, access friction or operational burden becomes unacceptable.



Keep two architectures for a final owner decision:

**A. Fly.io — lower infrastructure-management burden**
- Cloudflare Pages or Fly static assets for the PWA.
- One Fly Machine for Fastify API and one for PowerSync Service.
- Managed PostgreSQL in GRU.
- Private networking between services.
- Add monitoring, backup/recovery and cost alerts.
- Validate memory, database tier, storage and monthly bill before selection.

Best when reducing Linux/PostgreSQL operational burden matters more than minimizing every dollar. The small Developer database tier is a concern that must be resolved before pilot.

**B. Vultr GRU — lowest-cost conventional VM path with more owner responsibility**
- One VM in São Paulo initially, sized after a resource test; 2 vCPU / 4 GB is the first realistic candidate to benchmark for the whole Compose stack.
- Existing reverse-proxy + API + PowerSync + PostgreSQL container topology.
- Encrypted backups stored outside the VM and tested restores.
- Separate staging and pilot data; never mix synthetic evaluation data with real learner data.

Best when a single predictable VM bill and Brazil region matter, and an operator is willing to own Linux, Docker, PostgreSQL and incident response. It is not managed hosting.

A hybrid Pages + Fly API/PowerSync + Fly PostgreSQL arrangement may give a better balance, but the static frontend is not the cost driver; stateful services and operations are.

## 5. What “free” does and does not mean

The frontend can plausibly remain free at small scale. The complete backend should not be promised as free:
- An always-on API and PowerSync Service consume compute.
- A durable PostgreSQL database needs storage, backups and recovery.
- A free tier may sleep, pause, expire, cap transfer or omit backups.
- Domains, email delivery, monitoring, object storage, taxes and currency conversion can add cost.
- Promotional credits are temporary and must not be used as the long-term cost model.

A sensible initial target is a small but explicitly budgeted paid footprint rather than a fragile collection of free tiers.

## 6. Remaining hosting decisions after LLP-DEC-018

The architecture and beta host are selected; the following operational choices remain pending. Recommendations are proposals, not approvals:

1. **Network access:** Tailscale-only is recommended for the closed beta; Lucas has not confirmed it. It requires every tester to install Tailscale and be invited. Tailscale is not application authentication.
2. **Availability:** Explicitly accept Mac sleep/power/network/maintenance downtime; clients must work offline and retry. Lucas has not confirmed this. If unacceptable, choose a paid always-on host or evaluate Cloudflare later.
3. **Backups:** Daily encrypted off-Mac backups and periodic restore drills are recommended. Destination, key ownership and retention remain undecided and nothing is configured.
4. **Data boundary:** Synthetic/non-personal data only until OQ-014 is resolved and approved is recommended. Lucas has not confirmed this default; a private beta can still process personal data.
5. **JWT configuration:** Lucas must provide the exact issuer, audience, trusted JWKS/metadata URL, accepted algorithms and token profile. The API must fail closed; these values are not guessed.
6. **Account mapping:** Decide principal-to-learner cardinality, invitations, revocation and recovery. A simple one-principal/one-learner beta mapping is recommended unless requirements say otherwise.
7. **Protocol acceptance:** Review and approve OQ-013 details, especially conflict UX, browser persistence matrix, cursor/outbox recovery and schema compatibility. The protocol design is separate from implementation authorization.
8. **Migration trigger and budget:** Keep Mac for the bounded beta; migrate to a Brazil-region VPS if availability or operations require it. Set a monthly ceiling and Cloudflare evaluation criteria.
9. **Data lifecycle:** Approve export, retention, deletion, tombstone compaction and backup-retention behavior before any personal data.

No accounts, services, deployment, spend, local changes or database changes are authorized by this assessment.

## 7. Sources

- [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/) — current build, asset and deployment limits.
- [Cloudflare Workers pricing](https://www.cloudflare.com/plans/developer-platform-pricing/) — Free request and CPU limits.
- [Fly.io pricing](https://fly.io/pricing/) — Machines, storage, egress and Managed Postgres pricing.
- [Fly.io regions](https://docs.fly.io/reference/regions/) — GRU availability for applications and Managed Postgres.
- [Render pricing](https://render.com/pricing) — service and database pricing.
- [Render regions](https://render.com/docs/regions) — available service/datastore regions.
- [Neon plans](https://neon.com/docs/introduction/plans) — free plan quotas and scale-to-zero behavior.
- [Supabase pricing](https://supabase.com/pricing) and [free project pausing](https://supabase.com/docs/guides/platform/free-project-pausing) — Free and Pro limits.
- [Vultr Cloud Compute overview](https://docs.vultr.com/product-overviews/cloud-compute) — product overview; region-specific pricing should be verified in the console. The São Paulo estimates above use a current public provider-API price mirror and are not a contractual quote.
- [Hetzner locations](https://docs.hetzner.com/cloud/general/locations/) — current network zones; no Brazil location is listed.

## 8. Status

This is a comparative assessment, not an approved architecture decision. It does not authorize account creation, spend, cloud resources, DNS changes, deployment, production data, CI/CD or a pilot. Recheck prices, quotas, region availability, DPA/subprocessor terms and backup behavior immediately before any future selection.
