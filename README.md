# Language Learning Platform

An evidence-based, adaptive and language-agnostic language-learning platform.

**Status:** Documentation and design foundation; no application code or learner-facing release exists. The V0 product foundation and core architecture contracts have been selected/approved, but implementation remains separately gated. The first en-US experimental content batch exists as unapproved drafts only.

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
5. [V0 plan revision 2](docs/architecture/v0-plan-revision-2.md) — consolidated architecture and backlog; not implementation authorization.
6. [Design-review-03 ticket specifications](docs/architecture/design-review-03-ticket-specifications.md) — proposed V0-001–V0-029 scopes, dependencies, gates and acceptance criteria; not implementation authorization.
7. [Brazilian Portuguese and American English research review](docs/research/brazilian-portuguese-american-english-review.md) — targeted findings for both learning directions; not an approved syllabus or proof of effectiveness.
8. [Open questions](docs/decisions/open-questions.md) — unresolved decisions and external prerequisites.
9. [A1-01 draft item set — Revision 2](docs/pedagogy/a1-01-basic-personal-introductions-draft-items-v2.md) — 36 author-audited but still unapproved draft items.
10. [A1-01 author-side quality audit](docs/pedagogy/a1-01-author-side-quality-audit.md) — per-item findings and outstanding independent-review gates.
11. [A1-01 reviewer brief](docs/pedagogy/a1-01-reviewer-brief.md) — requested reviewer qualifications, scope, checks and effort estimate.
12. [A1-01 review packet template](docs/pedagogy/a1-01-review-packet-template.md) — version-specific review records, 36-item coverage matrix and US-usage checklist.
11. [A1-01 original draft — Revision 1](docs/pedagogy/a1-01-basic-personal-introductions-draft-items.md) — retained unchanged for provenance.

## Current decision baseline

- Initial learners: adults aged 18+, with both initial language directions and an A1–A2 starting curriculum ([LLP-DEC-002](docs/decisions/initial-learner-profile.md)).
- Product: web-first installable PWA; local-first with backend synchronization.
- Selected V0 foundation: React + TypeScript + Vite PWA; PowerSync Web with OPFS-backed SQLite; Node.js 26 + TypeScript + Fastify modular monolith; PostgreSQL 18.x; Vitest and Playwright ([LLP-DEC-011](docs/decisions/technology-foundation.md)).
- Approved architecture and domain/evidence/content contracts are recorded in [LLP-DEC-012](docs/decisions/README.md) and [LLP-DEC-014](docs/decisions/README.md). The bounded PowerSync acceptance evaluation remains a mandatory pre-implementation gate.
- Core learning does not require runtime LLM/cloud AI; V0 audio is TTS-first.
- Content governance distinguishes schema, linguistic, pedagogical, assessment-validity and rights gates. The initial author self-review policy and first experimental target direction (pt-BR learners of en-US) are recorded in [LLP-DEC-016](docs/decisions/LLP-DEC-016-content-governance-for-v0-007.md) and [LLP-DEC-017](docs/decisions/LLP-DEC-017-first-experimental-batch-en-us.md).
- The 36 A1-01 items are unapproved drafts. They are not cleared for learner use, pilot or normal release. Independent qualified review and rights clearance remain required for normal release.

These decisions establish design constraints; they do not authorize application implementation, deployment, data collection, a pilot, CI/GitHub Actions, a pull request or merge.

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
- Documents are labelled **Requirement**, **Proposal**, **Open** or **Approved** as applicable.
- A selected technology or approved design is not implementation authorization; implementation requires its own bounded approval and satisfied prerequisites.
- No license has been selected. Do not add a LICENSE file until Lucas confirms the intended license.
