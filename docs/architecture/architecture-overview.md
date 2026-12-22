# Architecture Overview

Status: Draft. **Requirements and constraints only.** No technology, framework, data store, platform or implementation approach has been chosen. These are decisions for the architect ([open-questions](../decisions/open-questions.md)).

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

Application platforms, languages and frameworks, storage, backend vs local-first split, synchronization approach, speech technology, hosting, authentication, analytics. See [open-questions](../decisions/open-questions.md).

Do not infer a choice from any wording in these documents.
