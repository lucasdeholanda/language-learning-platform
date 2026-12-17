# Product Requirements

Status: Draft. High-level, technology-neutral. IDs are for reference only; priorities and phases are proposals ([roadmap](roadmap.md)).

## Functional

| ID | Requirement | Detail in |
|---|---|---|
| FR-1 | Teach vocabulary in context with spaced retrieval | [learning-model](../pedagogy/learning-model.md) |
| FR-2 | Provide explicit grammar instruction linked to practice | [learning-model](../pedagogy/learning-model.md) |
| FR-3 | Provide graded reading and listening input | [learning-model](../pedagogy/learning-model.md) |
| FR-4 | Provide speaking and writing tasks with corrective feedback | [learning-model](../pedagogy/learning-model.md) |
| FR-5 | Provide pronunciation and phonetic training | [learning-model](../pedagogy/learning-model.md) |
| FR-6 | Maintain a learner model with separate dimensions and knowledge types | [proficiency-framework](../pedagogy/proficiency-framework.md) |
| FR-7 | Schedule adaptive review | [learning-model](../pedagogy/learning-model.md) |
| FR-8 | Assess proficiency and report an estimated CEFR level per dimension | [assessment-and-evidence](../research/assessment-and-evidence.md) |
| FR-9 | Support en-US → pt-BR and pt-BR → en-US | [language-specific-requirements](../pedagogy/language-specific-requirements.md) |
| FR-10 | Allow new languages to be added through configuration and content | [language-agnostic-design](../architecture/language-agnostic-design.md) |
| FR-11 | Use varied exercise types; translation is one tool, not the basis of all exercises | [learning-model](../pedagogy/learning-model.md#translation) |
| FR-12 | Separate content difficulty from learner proficiency | [curriculum-design](../pedagogy/curriculum-design.md#content-requirements) |
| FR-13 | Let learners export their data (portability) | [architecture-overview](../architecture/architecture-overview.md) |
| FR-14 | Gamification, if any, must not override pedagogical decisions | [user-experience](user-experience.md) |

## Non-functional

| ID | Requirement | Detail in |
|---|---|---|
| NFR-1 | Core study works offline and synchronizes | [offline-first-requirements](../architecture/offline-first-requirements.md) |
| NFR-2 | AI providers replaceable; AI content untrusted until reviewed | [ai-integration-principles](../architecture/ai-integration-principles.md) |
| NFR-3 | Proficiency estimates are traceable to evidence; insufficient evidence is distinguished from poor performance | [proficiency-framework](../pedagogy/proficiency-framework.md#requirements-on-the-proficiency-model) |
| NFR-6 | Educational content has provenance, versioning and validation status | [curriculum-design](../pedagogy/curriculum-design.md#content-requirements) |
| NFR-7 | Core learning functionality does not depend on an LLM | [ai-integration-principles](../architecture/ai-integration-principles.md) |
| NFR-8 | Assessment exercises measure the abilities they claim to measure | [assessment-and-evidence](../research/assessment-and-evidence.md) |
| NFR-4 | Privacy and legal compliance defined before learner data is collected | [OQ-014](../decisions/open-questions.md#oq-014) |
| NFR-5 | Accessibility requirements defined | [OQ-018](../decisions/open-questions.md#oq-018) |

## Out of scope for now

Implementation, technology selection, monetization, social features. See [open-questions](../decisions/open-questions.md).
