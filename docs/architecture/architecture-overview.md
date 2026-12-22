# Architecture Overview

Status: Draft. Requirements and constraints plus selected technology foundation. Lucas selected the demo/V0 stack in [LLP-DEC-011](../decisions/technology-foundation.md): React + TypeScript + Vite PWA; PowerSync Web with persistent OPFS-backed SQLite subject to a mandatory synthetic-data acceptance gate; Node.js 26 LTS + TypeScript + Fastify modular monolith; PostgreSQL 18.x; Vitest and Playwright. The approved architectural direction is local-first with backend synchronization ([LLP-DEC-003](../decisions/local-first-synchronization.md)); detailed synchronization contracts remain open under OQ-013. Architecture/package boundaries and V0-003A–D contracts are approved under [LLP-DEC-012](../decisions/architecture-contracts-and-boundaries.md); V0-004 and V0-011A are approved under [LLP-DEC-014](../decisions/architecture-contract-approvals.md); V0-005 is an approved governance baseline but is not operational until its roles/rights/release prerequisites are met; [V0-006 design](v0-006-workspace-and-package-boundaries-design.md) and npm workspaces are approved, with implementation still gated. The [PowerSync acceptance evaluation](powersync-acceptance-evaluation-plan.md) and browser test matrix are approved under LLP-DEC-013/014, but both local execution phases need separate Lucas approval. Technology selection does not authorize implementation.

## Required capabilities

Derived from [learning-model](../pedagogy/learning-model.md) and [requirements](../product/requirements.md):

| Capability | Source of requirement |
|---|---|
| Hold a shared learner model with traceable assessment evidence and separate representations of observed performance, estimated ability and uncertainty across dimensions, constructs, subskills and assessment modes | [proficiency-framework](../pedagogy/proficiency-framework.md) |
| Schedule adaptive review | [learning-model](../pedagogy/learning-model.md) |
| Deliver and sequence curriculum content with provenance | [curriculum-design](../pedagogy/curriculum-design.md) |
| Record and score assessment evidence, including speech and writing | [assessment-and-evidence](../research/assessment-and-evidence.md) |
| Support new languages through configuration and content | [language-agnostic-design](language-agnostic-design.md) |
| Integrate replaceable AI services under review gates | [ai-integration-principles](ai-integration-principles.md) |
| Work offline and synchronize | [offline-first-requirements](offline-first-requirements.md) |

## Constraints

1. Language-specific logic must not be hard-coded in the learning engine.
2. AI providers must be replaceable.
3. AI-generated educational content is untrusted until reviewed.
4. Core study must function without connectivity.
5. Learner data handling must satisfy privacy requirements to be defined ([OQ-014](../decisions/open-questions.md#oq-014)).
6. Assessment evidence and proficiency estimates must be traceable to the relevant task, scoring method, conditions and underlying evidence ([proficiency-framework](../pedagogy/proficiency-framework.md#requirements-on-the-proficiency-model)).
7. Insufficient evidence and inconclusive evidence are represented distinctly from demonstrated poor performance; absence of adequate evidence must not be treated as weakness.
8. Educational content carries provenance, versioning and validation status ([curriculum-design](../pedagogy/curriculum-design.md#content-requirements)).
9. Core learning functionality must not depend on an LLM ([ai-integration-principles](ai-integration-principles.md)).
10. Data portability is required: learners can obtain their own data in a documented, reusable form. Scope and format are open ([OQ-014](../decisions/open-questions.md#oq-014)).
11. Learning principles are kept distinguishable from implementation hypotheses, in design records as well as in research ([research-overview](../research/research-overview.md#learning-principle-vs-software-implementation)).
12. Privacy, accessibility, offline support and synchronization are cross-cutting requirements on every phase, not deferred features ([roadmap](../product/roadmap.md#cross-cutting-requirements)).

## Not decided

The platform and technology foundation are selected in LLP-DEC-010/011. The PowerSync acceptance gate remains unexecuted; detailed synchronization protocol, identity/account model, hosting, speech technology and analytics remain open or gated. npm workspaces are selected; V0-004/V0-011A are approved; V0-005 governance is not yet operational. V0-002B boundaries are approved; workspace implementation is not. The local-first/backend-synchronization direction itself is approved by [LLP-DEC-003](../decisions/local-first-synchronization.md); see [open-questions](../decisions/open-questions.md) for unresolved details.

Do not infer a choice from any wording in these documents.
