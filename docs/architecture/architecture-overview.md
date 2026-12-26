# Architecture Overview

Status: Draft. Requirements and constraints plus selected technology foundation. Lucas's current private-beta selection is recorded in [LLP-DEC-018](../decisions/LLP-DEC-018-mac-hosted-application-owned-sync-private-beta.md): React + TypeScript + Vite PWA; application-owned Node.js 26 LTS + TypeScript + Fastify sync API; PostgreSQL 18.x; MacBook M1 temporary host. This supersedes the PowerSync portion of LLP-DEC-011 for the beta; Cloudflare Workers/D1 remains a later option. The protocol design is in [application-owned-sync-protocol-design](application-owned-sync-protocol-design-2026-12-26.md); protocol acceptance, JWT trust configuration, client persistence/browser matrix and operational defaults remain open under OQ-013/OQ-014 and DEC-018. The approved local-first direction ([LLP-DEC-003](../decisions/local-first-synchronization.md)), PWA target ([LLP-DEC-010](../decisions/web-first-pwa.md)) and architecture/package boundaries ([LLP-DEC-012](../decisions/architecture-contracts-and-boundaries.md)) remain unchanged. PowerSync-specific evaluation authorization DEC-013 is closed for this beta. Technology selection does not authorize implementation.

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

The platform and technology foundation are selected in LLP-DEC-010/011. The PowerSync acceptance gate is superseded for the beta by LLP-DEC-018; own-sync protocol acceptance, identity/account model, operational defaults, speech technology and analytics remain open or gated. npm workspaces are selected; V0-004/V0-011A are approved; V0-005 governance is not yet operational. V0-002B boundaries are approved; workspace implementation is not. The local-first/backend-synchronization direction itself is approved by [LLP-DEC-003](../decisions/local-first-synchronization.md); see [open-questions](../decisions/open-questions.md) for unresolved details.

Do not infer a choice from any wording in these documents.
