# Language Learning Platform

An evidence-based, adaptive and language-agnostic language-learning platform.

**Status:** Documentation and design foundation. The application-owned sync server source has passed source-level review but remains uncommitted; no learner-facing release or approved external pilot exists. Product and architecture decisions are approved, but implementation, deployment and use of real learner data remain separately gated. The first en-US experimental content batch exists as unapproved drafts only.

## Goal

Teach second languages using established second-language-acquisition (SLA) research, and measure actual proficiency rather than exercise completion or streaks.

Initial language directions:

| Direction | Code |
|---|---|
| American English → Brazilian Portuguese | en-US → pt-BR |
| Brazilian Portuguese → American English | pt-BR → en-US |

The long-term aim is a language-agnostic engine: new languages should be added as configuration and content, not by rewriting the learning engine.

## Reading order for agents and contributors

1. [AGENTS.md](AGENTS.md) — operating rules (read first).
2. [Product vision](docs/vision/product-vision.md)
3. [Learning model](docs/pedagogy/learning-model.md) and [proficiency framework](docs/pedagogy/proficiency-framework.md)
4. [Architecture overview](docs/architecture/architecture-overview.md)
5. [V0 plan revision 2](docs/architecture/v0-plan-revision-2.md) — historical consolidated design proposal with a current-decision reconciliation section; not implementation authorization.
6. [Design-review-03 ticket specifications](docs/architecture/design-review-03-ticket-specifications.md) — V0-001–V0-029 ticket baseline with later decision overlays; not implementation authorization.
7. [Brazilian Portuguese and American English research review](docs/research/brazilian-portuguese-american-english-review.md) — targeted findings for both learning directions; not an approved syllabus or proof of effectiveness.
8. [Open questions](docs/decisions/open-questions.md) — unresolved decisions and external prerequisites.
9. [A1-01 draft item set — Revision 2](docs/pedagogy/a1-01-basic-personal-introductions-draft-items-v2.md) — 36 author-audited but still unapproved draft items.
10. [A1-01 author-side quality audit](docs/pedagogy/a1-01-author-side-quality-audit.md) — per-item findings and outstanding independent-review gates.
11. [A1-01 reviewer brief](docs/pedagogy/a1-01-reviewer-brief.md) — requested reviewer qualifications, scope, checks and effort estimate.
12. [A1-01 review packet template](docs/pedagogy/a1-01-review-packet-template.md) — version-specific review records, 36-item coverage matrix and US-usage checklist.
13. [A1-01 original draft — Revision 1](docs/pedagogy/a1-01-basic-personal-introductions-draft-items.md) — retained unchanged for provenance.

## Current decision baseline

- **Roadmap/MVP:** five product phases; MVP is one complete representative A1 learning journey with multiple exercise types, deterministic feedback, pre-generated audio, progress persistence and synchronization. The AI tutor is deferred until tester feedback identifies a concrete educational problem and a separate decision is made ([DEC-021](docs/decisions/five-phase-roadmap-and-mvp.md)).
- **Client:** React + TypeScript + Vite installable PWA. One explicitly downloaded lesson must work offline; app updates wait for learner confirmation. Chrome on Windows/Android and Safari on iOS are supported targets; Firefox is best-effort ([DEC-010](docs/decisions/web-first-pwa.md), [DEC-025](docs/decisions/pwa-offline-and-browser-support.md)).
- **Server/data:** application-owned Node.js 26 + TypeScript + Fastify sync API and PostgreSQL 18.x. PowerSync is superseded for the beta; do not treat it as an active dependency ([DEC-018](docs/decisions/LLP-DEC-018-mac-hosted-application-owned-sync-private-beta.md), [DEC-022](docs/decisions/hosting-and-runtime-topology.md), [DEC-035](docs/decisions/local-compose-and-ci-policy.md)).
- **Hosting:** R$0 is a development-only constraint. When external testers are onboarded, use one small paid VPS, with Fastify serving the PWA and PostgreSQL on the same origin. Deployment is manual; CI is deferred ([DEC-022](docs/decisions/hosting-and-runtime-topology.md)).
- **Authentication:** the long-lived refresh credential is held only in an HttpOnly, Secure, SameSite=Strict cookie. A short-lived 15-minute access token is returned to the page, held in memory and sent as Bearer. This is not cookie authentication for every API request ([DEC-019](docs/decisions/identity-and-account-lifecycle.md)).
- **Workspace:** npm workspaces with sync-protocol and sync-client packages ([DEC-024](docs/decisions/npm-workspaces-and-sync-packages.md)).
- **Evidence/proficiency:** append-only evidence; Limited/Moderate/Strong are dimension-level proficiency states, not evidence-strength labels. No numeric learner grade or overall CEFR proficiency claim ([DEC-034](docs/decisions/minimal-append-only-evidence-and-proficiency.md)).
- **Content:** Markdown + YAML frontmatter release pipeline; A1-01 remains experimental until independent qualified review and rights clearance ([DEC-016](docs/decisions/LLP-DEC-016-content-governance-for-v0-007.md), [DEC-028](docs/decisions/a1-01-experimental-content-scope.md), [DEC-029](docs/decisions/content-provenance-and-asset-rights.md), [DEC-031](docs/decisions/markdown-yaml-content-pipeline.md)).
- **Interface:** pt-BR UI, English learning content, on-demand Portuguese help, WCAG 2.2 AA ([DEC-026](docs/decisions/interface-language-and-accessibility.md)).
- **Operations:** local Compose is PostgreSQL-only, Fastify runs on the host, and CI is deferred ([DEC-035](docs/decisions/local-compose-and-ci-policy.md)).

These decisions establish design constraints; they do not authorize application implementation, deployment, data collection, a pilot, CI/GitHub Actions, a pull request or merge. OQ-014 remains a hard gate before real learner data.

## Documentation map

| Area | Documents |
|---|---|
| Vision | [product-vision](docs/vision/product-vision.md), [product-principles](docs/vision/product-principles.md), [target-learners](docs/vision/target-learners.md) |
| Research | [research-overview](docs/research/research-overview.md), [learning-methods](docs/research/learning-methods.md), [assessment-and-evidence](docs/research/assessment-and-evidence.md), [Brazilian Portuguese and American English review](docs/research/brazilian-portuguese-american-english-review.md), [references](docs/research/references.md) |
| Pedagogy | [learning-model](docs/pedagogy/learning-model.md), [proficiency-framework](docs/pedagogy/proficiency-framework.md), [curriculum-design](docs/pedagogy/curriculum-design.md), [language-specific-requirements](docs/pedagogy/language-specific-requirements.md), [A1-01 batch design](docs/pedagogy/a1-01-basic-personal-introductions-batch-design.md), [A1-01 draft items — Revision 2](docs/pedagogy/a1-01-basic-personal-introductions-draft-items-v2.md) |
| Architecture | [architecture-overview](docs/architecture/architecture-overview.md), [v0-plan-revision-2](docs/architecture/v0-plan-revision-2.md), [language-agnostic-design](docs/architecture/language-agnostic-design.md), [ai-integration-principles](docs/architecture/ai-integration-principles.md), [offline-first-requirements](docs/architecture/offline-first-requirements.md) |
| Hosting research | [V0-029 hosting options assessment](docs/architecture/hosting-options-assessment.md) |
| Product | [requirements](docs/product/requirements.md), [user-experience](docs/product/user-experience.md), [roadmap](docs/product/roadmap.md) |
| Decisions | [Decision register](docs/decisions/README.md), [open questions](docs/decisions/open-questions.md) |
| Operations | [V0-026 pilot privacy and safeguards proposal](docs/operations/v0-026-pilot-privacy-and-safeguards-proposal.md), [local Docker operations](docs/operations/local-docker.md) |

## Conventions

- Each fact has one canonical home; other documents link to it instead of repeating it.
- Documents are labelled Requirement, Proposal, Open or Approved as applicable.
- A selected technology or approved design is not implementation authorization; implementation requires its own bounded approval and satisfied prerequisites.
- No license has been selected. Do not add a LICENSE file until Lucas confirms the intended license.
