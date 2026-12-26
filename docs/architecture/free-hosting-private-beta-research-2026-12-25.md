# Free hosting options for the private beta

**Date:** 2026-12-25  
**Scope:** Private beta for a few invited testers; synthetic or non-personal data only.  
**Status:** Research/design only. No accounts, services, DNS, databases, tunnels, or deployment changes created.

## Executive recommendation

Two routes are credible:

1. **Managed pilot:** Supabase Free (PostgreSQL) + PowerSync Cloud Free + a stateless API on Cloudflare Workers or Vercel Hobby. This minimizes operations, but is conditional on PowerSync Cloud reaching Supabase Free's IPv6-only direct database endpoint and on Supabase not pausing the project for low activity.
2. **Portable full stack:** Oracle Cloud Infrastructure (OCI) Always Free Ampere A1 VM running the existing Compose stack (Postgres + self-hosted PowerSync + Node API + Caddy). The nominal allowance is generous, but Brazilian account eligibility, São Paulo capacity and idle-instance reclamation are real risks.

Aiven Free PostgreSQL is another managed database candidate, but the required replication role/settings must be proven. Neon Free supports logical replication, but a persistent PowerSync subscriber keeps Neon compute awake; the Free compute allowance is insufficient for a month of continuous connection.

**No hosting option resolves the JWT issuer-validation blocker.**

## Why the architecture matters

PowerSync's PostgreSQL source requires logical replication, a replication-capable database role with read access, and a logical publication named exactly powersync. The existing project publication is FOR ALL TABLES; this research does not propose changing it. PowerSync needs a long-running connection to consume WAL. Platforms that sleep the database or bill for continuous compute are poor fits.

References:
- https://docs.powersync.com/configuration/source-db/setup
- https://docs.powersync.com/intro/setup-guide
- https://powersync.com/pricing

## 1. Supabase Free PostgreSQL + PowerSync Cloud Free

**Free duration and limits**
- Supabase Free is $0 with no published trial expiry; maximum 2 active projects.
- 500 MB database/project, 5 GB egress, 5 GB cached egress, 1 GB file storage, shared compute listed as 500 MB RAM.
- No automatic backups or PITR on Free.
- Free projects can be paused after roughly 7 days of insufficient database activity.
- Supabase documents 5 replication slots and 5 WAL senders on Nano (Free).
- Logical replication is supported; settings such as max_slot_wal_keep_size are CLI-managed.

**PowerSync compatibility**
- Supabase is explicitly documented by PowerSync as a supported PostgreSQL source; logical replication is enabled by default.
- Critical network issue: Supabase direct database connections use IPv6 by default. Its shared pooler is IPv4-only, but PowerSync requires a direct logical replication connection and cannot use the pooler for this. The IPv4 add-on is available on Pro and above, not Free.
- Therefore this pairing depends on PowerSync Cloud having IPv6 connectivity to Supabase's direct endpoint. I found no definitive public guarantee for that exact path. It must be tested before choosing this route.
- A persistent replication connection may count as activity, but Supabase's pause policy is based on low user database activity. Do not assume a replication socket alone prevents pausing.

**PowerSync Cloud Free**
- $0/month, no credit card according to the pricing page.
- 2 GB data synced/month; 500 MB hosted on PowerSync Service; 50 peak concurrent clients; 2 service instances; 1 source DB connection per instance.
- Free projects are deactivated after one week of inactivity.
- Pro starts at $49/month and removes inactivity deactivation.
- PowerSync Cloud lists Brazil as a processing location; confirm Brazil is selectable for this specific project/account at creation time.

**API and HTTPS**
- A stateless HTTP API can run on Cloudflare Workers Free or Vercel Hobby. Platform HTTPS removes the need for a separate Caddy container.
- Cloudflare Workers Free: 100,000 requests/day, 10 ms CPU/request, 128 MB memory, global edge execution. It is not a conventional always-running Node server; the API must fit the Workers runtime and CPU limit.
- Vercel Hobby: free for personal/non-commercial use; published allowances include 1 million function invocations, 100 GB fast data transfer, 4 CPU-hours and 360 GB-hours provisioned memory. Hobby function max duration is 300 seconds. It is request/function hosting, not a persistent Node daemon or PowerSync host.
- A static frontend can be served through Cloudflare Pages or Vercel.

**Region/latency**
- Supabase has São Paulo (sa-east-1), the natural database region for users in Recife.
- PowerSync Cloud lists Brazil as an available processing location; verify the actual project region selection and endpoint.
- Cloudflare Workers execute globally; Vercel Hobby defaults to North Virginia (iad1) unless a supported function region is configured. Keep API and database regions aligned where possible.
- Measure real end-to-end latency; geography alone does not guarantee the route.

**Data, payment and migration**
- Supabase Free and PowerSync Cloud Free do not advertise a credit-card requirement.
- Supabase can export with standard PostgreSQL tools. Region cannot be changed in place; migration to another region requires a new project and data migration.
- PowerSync Cloud to self-hosted later is a configuration/endpoint and operational migration; plan and test a sync cutover/rebootstrap.
- Risks: no Supabase Free automatic backups; export your own backups. Supabase pause and PowerSync deactivation can interrupt beta access. Free usage limits are not a production guarantee.

**Assessment:** Best managed pilot if IPv6 connectivity from PowerSync Cloud to Supabase Free is confirmed.

References:
- https://supabase.com/pricing
- https://supabase.com/docs/guides/platform/compute-and-disk
- https://supabase.com/docs/guides/database/replication
- https://supabase.com/docs/guides/database/connecting-to-postgres
- https://supabase.com/docs/guides/platform/regions
- https://supabase.com/docs/guides/platform/free-project-pausing
- https://docs.powersync.com/configuration/source-db/setup
- https://powersync.com/pricing
- https://powersync.com/legal/subprocessors
- https://developers.cloudflare.com/workers/platform/limits/
- https://vercel.com/docs/plans/hobby
- https://vercel.com/docs/functions/limitations

## 2. Aiven Free PostgreSQL + PowerSync Cloud Free

**Free duration and limits**
- $0 indefinitely; no credit card.
- 1 CPU, 1 GB RAM, 1 GB disk; single node; max 20 connections.
- Monitoring/logs and backups are advertised.
- No connection pooling, no VPC, no static IPs, no integrations, no SLA/support service.
- Aiven can power off services with no initial use or no continuing activity, with notification. It can change cloud provider, region or configuration.
- Free pricing says the exact cloud/region cannot be selected; São Paulo placement and latency are not guaranteed.

**PowerSync compatibility**
- Aiven supports PostgreSQL, but the reviewed free-tier documentation does not establish that its Free service grants the exact REPLICATION privilege and publication/slot behavior PowerSync requires.
- Aiven's logical replication guide documents replication to Aiven and source-side requirements, but does not prove an Aiven Free instance can serve as a PowerSync publisher.
- Treat as unverified until a test confirms wal_level=logical, a replication-capable role, publication creation and a persistent logical replication session.
- A continuous PowerSync consumer may prevent inactivity shutdown, but Aiven does not promise an always-on Free service.

**Migration and risks**
- Standard PostgreSQL export/restore is available. Aiven says upgrading a Free service preserves data and connection details.
- 1 GB storage and 20 connections are tight; no HA or SLA. Verify backup retention and restore/export capability in the console.
- No card required. Region is not guaranteed.

**Assessment:** Worth a compatibility experiment, but less predictable than Supabase for Brazil and not yet confirmed as a PowerSync source.

References:
- https://aiven.io/docs/products/postgresql/concepts/pg-free-tier
- https://aiven.io/pricing/postgresql
- https://aiven.io/docs/products/postgresql/howto/setup-logical-replication

## 3. Neon Free PostgreSQL + PowerSync Cloud Free

**Free duration and limits**
- $0 indefinitely; no credit card required.
- 100 CU-hours/project/month; 1 GB PostgreSQL storage/project (up to 20 GB total); 5 GB public network transfer/project/month; 10 branches/project.
- Compute scales to zero after 5 minutes. Free cannot disable scale-to-zero.
- When monthly compute or egress allowance is exhausted, compute is suspended until reset or upgrade.

**PowerSync compatibility**
- Neon supports logical replication and documents enabling wal_level=logical and creating a replication role.
- Critical incompatibility with a long-running subscriber: Neon explicitly says a connected logical replication subscriber keeps a Neon publisher compute active and prevents scale-to-zero.
- Minimum compute is 0.25 CU (1 GB RAM). At that minimum, 100 CU-hours buys 400 hours, about 16.7 days in a 30-day month. A continuously connected PowerSync Service therefore exceeds Free compute allowance before month-end. Logical replication egress also counts toward the 5 GB public transfer allowance.
- It could work for short demos or intermittent experiments if the replication connection is disconnected, but that is not a sensible always-available PowerSync beta.

**Region, migration and risks**
- Neon offers AWS São Paulo (aws-sa-east-1) for PostgreSQL.
- No card required. Standard PostgreSQL export/restore; paid Neon plans can disable scale-to-zero.
- Risk: compute quota and egress suspension; persistent replication defeats the Free plan's main cost optimization.

**Assessment:** Not recommended as the live PowerSync source on Free.

References:
- https://neon.com/docs/introduction/plans
- https://neon.com/docs/guides/logical-replication-guide
- https://neon.com/docs/guides/scale-to-zero-guide
- https://neon.com/docs/introduction/regions

## 4. Oracle Cloud Infrastructure Always Free Ampere A1 — self-host everything

**Free duration and limits**
- Always Free compute resources are available for the life of an eligible account, subject to terms and reclamation.
- Ampere A1 allowance: 1,500 OCPU-hours and 9,000 GB-hours/month, equivalent to 2 OCPUs and 12 GB RAM continuously; 200 GB total Always Free block volume storage for boot volumes.
- Enough capacity on paper for a small Compose stack: PostgreSQL, PowerSync, Node API and Caddy.
- No managed database expiry or app-service sleep; the VM can run continuously.
- Idle Always Free compute may be reclaimed if, over 7 days, CPU p95 is below 20%, network utilization below 20%, and (for A1) memory utilization below 20%. A low-traffic private beta may meet these criteria. Do not rely on artificial traffic to evade reclamation.
- A1 capacity may be unavailable in the chosen availability domain.

**Brazil-specific account issue**
- Oracle says Free Trial credits are not available to individual customer accounts in Brazil. Always Free resources are described separately, but the practical signup/eligibility path for a Brazilian individual should be confirmed before treating this option as available.
- Oracle requires a credit/debit card for identity verification and may place a temporary authorization hold. Do not assume the $300/30-day trial is available in Brazil.
- Always Free compute must be created in the tenancy's home region. Confirm São Paulo home-region availability and A1 capacity before account creation.

**PowerSync, region and migration**
- Self-hosted PowerSync is a long-running service and can run on the VM. PostgreSQL logical replication is under our control; the current FOR ALL TABLES publication and WAL settings can be preserved.
- Check ARM64 manifests for the exact pinned images. Keep application logic architecture-neutral so it can later move to AMD64 Linux.
- Caddy provides HTTPS; a domain name may still cost money unless a free hostname is acceptable.
- If the home region is São Paulo and A1 capacity exists, latency should be favorable for Recife.
- We own backups, patching, firewall, TLS, monitoring and recovery. Migration is straightforward: same Compose stack on a paid Linux VPS, logical backup/restore, no raw data-directory copying between major versions/architectures.

**Assessment:** Best technical fit for preserving the existing architecture and avoiding managed-service incompatibilities, if Lucas can obtain the tenancy and accepts server operations/reclamation risk. Not the lowest-operations option.

References:
- https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm
- https://docs.oracle.com/pt-br/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm
- https://www.oracle.com/cloud/free/faq/

## 5. Railway Free — API or short-lived prototype, not the PowerSync stack

- $0 ongoing plan with $5 resource usage each month; new accounts also get a one-time 30-day trial with $5. No card required.
- One project, up to 3 services; each up to 1 vCPU / 0.5 GB RAM; one 0.5 GB volume and one 10 GB bucket. PostgreSQL template available as a single-node database.
- Services sleep after 5–10 minutes without outbound traffic and wake on request. A worker that polls, holds a WebSocket or maintains an open DB connection stays awake and consumes credits.
- Free plan cannot select a region; Railway chooses for services without a volume. Published regions include US West, US East, Amsterdam and Singapore, not Brazil.
- $5 covers roughly one 500 MB RAM service continuously, or 0.25 vCPU continuously, or 100 GB egress. Mixed usage draws from the same allowance. When exhausted, services stop until next cycle or upgrade.
- Three services could fit the count, but the persistent PowerSync-to-Postgres connection keeps services active and burns credits. Logical replication role/settings on the managed/template Postgres are not established by the Free plan description.
- Generated HTTPS means Caddy is unnecessary. PostgreSQL export/restore is possible, but 0.5 GB volume is restrictive.

**Assessment:** Good for a stateless API preview, not a reliable always-on PowerSync + Postgres host.

References:
- https://docs.railway.com/pricing/free-plan
- https://docs.railway.com/deployments/regions

## 6. Render Free — unsuitable for a persistent PowerSync beta

- Free web services and static sites; 750 free instance hours/workspace/month.
- Free web services sleep after 15 minutes without inbound HTTP/WebSocket traffic; wake-up takes about one minute.
- Free web services have ephemeral filesystems and cannot attach persistent disks.
- Free Render Postgres: 1 GB, expires 30 days after creation; 14-day grace period to upgrade before deletion.
- No backups or managed connection pooling on Free Postgres; it may restart or undergo maintenance at any time.
- Regions: Oregon, Ohio, Virginia, Frankfurt and Singapore; no Brazil region.
- The free Postgres expiry alone rules it out as a persistent source. Required logical replication privileges/settings are not established by the free-plan docs. Caddy is unnecessary for Render web services because HTTPS is provided.

**Assessment:** Fine for an API demo or static frontend, not the database/PowerSync foundation.

References:
- https://render.com/docs/free
- https://render.com/docs/regions

## 7. Fly.io Free — not truly no-cost

- Current Free plan: $0/month with $5 monthly usage credit, up to 3 Machines/3 Sprites. Card required for recurring $5 allowance; a $1 welcome credit without card is described in the pricing FAQ.
- Machines, volumes, bandwidth and Developer Managed Postgres all draw from the allowance. When exhausted, account moves to paid Developer usage.
- No Brazil region verified in the current published regional list.
- Persistent containers are possible, but a continuously running Postgres + PowerSync + API stack is likely to exceed $5/month.
- Standard PostgreSQL dump/restore provides migration path; volumes and deployment config remain Fly-specific.

**Assessment:** Not recommended under strict zero-spend/no-card requirements. Treat it as a low-cost paid option, not a dependable free tier.

Reference: https://fly.io/pricing/

## API-only options

### Cloudflare Workers Free
- $0; 100,000 requests/day, 10 ms CPU/request, 128 MB memory, 50 subrequests/request.
- No persistent Node process; API must be adapted to Workers runtime and stay within CPU limits.
- Good for a small stateless HTTP API and global HTTPS; not a PostgreSQL server or PowerSync host.
- Global edge execution is not a single Brazil-resident app region. No card required for Free.

Reference: https://developers.cloudflare.com/workers/platform/limits/

### Vercel Hobby
- Free for personal/non-commercial projects. Published limits include 1 million function invocations, 100 GB fast data transfer, 4 CPU-hours, 360 GB-hours provisioned memory; Hobby function max duration is 300 seconds.
- Default function region is North Virginia (iad1); it is not a persistent Node server.
- Good for stateless Node-compatible API/frontend, not PowerSync's long-running process.
- Verify Hobby acceptable-use terms before using it for a product intended to become commercial.

References:
- https://vercel.com/docs/plans/hobby
- https://vercel.com/docs/functions/limitations

## Comparison

| Option | Logical replication | Persistent PowerSync | Brazil placement | Verdict |
|---|---|---|---|---|
| Supabase Free + PowerSync Cloud Free | Supported | Yes, subject to IPv6 and inactivity tests | São Paulo DB; PowerSync Brazil region | Best managed option, conditional |
| Aiven Free + PowerSync Cloud Free | Required privileges unverified | Potentially; service may power off when inactive | Free region not guaranteed | Test candidate |
| Neon Free + PowerSync Cloud Free | Supported | Technically yes, but persistent subscriber exhausts compute allowance | São Paulo DB | Reject for always-on beta |
| OCI A1 Always Free, self-host all | Fully controllable | Yes | São Paulo if tenancy/capacity allow | Best full-stack fit, operational risk |
| Railway Free | Template support unverified | Persistent worker burns monthly credits | Region not selectable on Free | API/demo only |
| Render Free | Not established | Sleep + DB expiry | No Brazil region | Reject |
| Fly.io Free | Possible with self-managed Postgres | Usage likely exceeds $5 | No Brazil region verified | Not truly free |
| Cloudflare Workers / Vercel | External DB only | No | Edge / default Virginia | API/frontend only |

## JWT issuer blocker

**No option changes it.** PowerSync Cloud and self-hosted PowerSync do not gain native issuer validation merely by changing hosting provider, database, CPU architecture or region.

Existing decision remains:
- Keep strict authentication.
- Do not weaken issuer validation.
- C1-B remains blocked pending a supported solution.
- No vendor issue or public post is authorized.

OQ-013B alternative transports remain a separate architecture evaluation. They could move authentication enforcement to a trusted application API only if all token claims and authorization are validated server-side and clients cannot bypass the API to reach protected sync paths. This is not a free-hosting workaround.

## Recommendation and Lucas decisions

**Recommended evaluation order**
1. Test Supabase Free in São Paulo + PowerSync Cloud Free in Brazil + stateless API on Cloudflare Workers or Vercel Hobby. First prove PowerSync Cloud can connect directly to Supabase Free's IPv6-only database endpoint. Second verify the Supabase project remains active with the logical replication stream.
2. If the managed pairing fails, investigate OCI Always Free A1 for the complete existing Compose stack, but first confirm Brazilian account eligibility, São Paulo home-region availability and A1 capacity.
3. Optionally test Aiven Free for replication role/slot compatibility and inactivity behavior.
4. Do not base the live beta on Neon Free, Railway Free or Render Free.

**Lucas decisions required**
- Public access: ordinary public HTTPS URL, or private access behind an access layer?
- Data: confirm synthetic/non-personal data only for the entire free-hosted beta. No real learning records, credentials or sensitive user data.
- Payment details: is a card for identity verification acceptable if not intentionally used for paid services? Particularly relevant to OCI.
- Operational burden: would Lucas accept maintaining a Linux VM (patching, firewall, backups, monitoring) for portability, or is managed hosting more important?
- Commercial terms: Vercel Hobby is for personal/non-commercial use. If the beta is commercial or monetized, avoid relying on it.

**Next investigation, without account creation**
- Verify PowerSync Cloud's actual IPv6 reachability to Supabase Free and confirm Brazil region selection.
- Verify OCI Brazilian individual Always Free signup and São Paulo A1 availability without creating an account.

Any account creation, card entry, public endpoint, DNS, firewall change or data upload requires Lucas's explicit approval.
