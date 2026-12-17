# Architecture Overview

Status: Draft. **Requirements and constraints only.** No technology, framework, data store, platform or implementation approach has been chosen. These are decisions for the architect ([open-questions](../decisions/open-questions.md)).

## Required capabilities

Derived from [learning-model](../pedagogy/learning-model.md) and [requirements](../product/requirements.md):

| Capability | Source of requirement |
|---|---|
| Hold a learner model with per-dimension, per-knowledge-type evidence and uncertainty | [proficiency-framework](../pedagogy/proficiency-framework.md) |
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
6. Evidence must be traceable: any proficiency estimate can be explained from recorded evidence.

## Not decided

Application platforms, languages and frameworks, storage, backend vs local-first split, synchronization approach, speech technology, hosting, authentication, analytics. See [open-questions](../decisions/open-questions.md).

Do not infer a choice from any wording in these documents.
