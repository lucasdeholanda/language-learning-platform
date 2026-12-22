# Language Learning Platform

An evidence-based, adaptive and language-agnostic language-learning platform.

**Status:** Documentation foundation only. No application code exists. Scope decisions D-01–D-07 are approved and recorded in [LLP-DEC-003–009](docs/decisions/); detailed architecture, technology selection and implementation contracts remain pending (see [open questions](docs/decisions/open-questions.md)).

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
5. [v0 plan revision 2](docs/architecture/v0-plan-revision-2.md) — consolidated architecture and backlog review; proposals only, not implementation authorization.
6. [DESIGN-REVIEW-03 ticket specifications](docs/architecture/design-review-03-ticket-specifications.md) — proposed V0-001–V0-029 scopes, dependencies, approval gates and acceptance criteria; not implementation authorization.
7. [Brazilian Portuguese and American English research review](docs/research/brazilian-portuguese-american-english-review.md) — targeted findings for both learning directions; draft research, not an approved syllabus.
8. [Open questions](docs/decisions/open-questions.md) — everything not yet decided.

## Documentation map

| Area | Documents |
|---|---|
| Vision | [product-vision](docs/vision/product-vision.md), [product-principles](docs/vision/product-principles.md), [target-learners](docs/vision/target-learners.md) |
| Research | [research-overview](docs/research/research-overview.md), [learning-methods](docs/research/learning-methods.md), [assessment-and-evidence](docs/research/assessment-and-evidence.md), [Brazilian Portuguese and American English review](docs/research/brazilian-portuguese-american-english-review.md), [references](docs/research/references.md) |
| Pedagogy | [learning-model](docs/pedagogy/learning-model.md), [proficiency-framework](docs/pedagogy/proficiency-framework.md), [curriculum-design](docs/pedagogy/curriculum-design.md), [language-specific-requirements](docs/pedagogy/language-specific-requirements.md) |
| Architecture | [architecture-overview](docs/architecture/architecture-overview.md), [v0-plan-revision-2](docs/architecture/v0-plan-revision-2.md), [language-agnostic-design](docs/architecture/language-agnostic-design.md), [ai-integration-principles](docs/architecture/ai-integration-principles.md), [offline-first-requirements](docs/architecture/offline-first-requirements.md) |
| Product | [requirements](docs/product/requirements.md), [user-experience](docs/product/user-experience.md), [roadmap](docs/product/roadmap.md) |
| Decisions | [Decision records LLP-DEC-001–009](docs/decisions/README.md), [open-questions](docs/decisions/open-questions.md) |

## Conventions

- Each fact has one canonical home; other documents link to it instead of repeating it.
- Documents are labelled **Requirement** (needed, technology-neutral), **Proposal** (suggested, not approved) or **Open** (undecided).
- Approved scope decisions are recorded in `docs/decisions/`; the demo/V0 technology stack is not selected until Lucas approves the evaluation recommendation.

## License

Not yet chosen (deferred). See [OQ-001](docs/decisions/open-questions.md#oq-001).
