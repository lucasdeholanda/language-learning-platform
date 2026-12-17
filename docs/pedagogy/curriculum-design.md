# Curriculum Design

Status: Draft. Requirements and open questions only. No syllabus has been written.

## Requirements

1. The curriculum is language-specific content on top of a language-agnostic structure ([language-agnostic-design](../architecture/language-agnostic-design.md)).
2. Units combine instruction, input, retrieval practice and production around communicative goals, not isolated word lists or grammar lists alone ([learning-model](learning-model.md)).
3. Each curriculum item is tagged with the dimension(s), knowledge type(s) and target proficiency it supports ([proficiency-framework](proficiency-framework.md)).
4. Vocabulary selection is informed by frequency and usefulness, with sources to be chosen ([OQ-009](../decisions/open-questions.md#oq-009)).
5. Content ordering is a default path. Progression may adapt to the learner model in later phases ([roadmap](../product/roadmap.md)).
6. Content licensing must be known for every external source.
7. Provenance, versioning, validation status and the separation of difficulty from proficiency: see [content requirements](#content-requirements).

## Content requirements

1. **Difficulty is not proficiency.** Content difficulty (a property of a text, audio, item or task) and learner proficiency (an estimate about a person) are separate concepts. Difficulty is not inferred only from a CEFR label, and a learner's proficiency is not defined by the difficulty of content they completed ([proficiency-framework](proficiency-framework.md)).
2. **Provenance, versioning and validation status.** Every educational content item records its provenance (source and authorship, including AI involvement), a version, and a validation status. Evidence from learners is tied to the content version.
3. **No automatic trust.** AI-generated content cannot automatically become trusted curriculum ([ai-integration-principles](../architecture/ai-integration-principles.md)).
4. **Assessment validity.** Exercises must measure the ability they claim to measure ([assessment-and-evidence](../research/assessment-and-evidence.md)).
5. **Translation is a tool, not the foundation.** Translation exercises are one option among others. Not every exercise starts from native-language translation.
6. **Pedagogy over gamification.** Game or reward mechanics must not override pedagogical decisions about what is practiced or when ([user-experience](../product/user-experience.md)).

## First scope (proposal)

Validated A1–A2 content for the two language directions ([roadmap](../product/roadmap.md#phase-2--validated-a1a2-curriculum)).

## Open

Unit structure, hours per level, grammar sequencing, text and audio sourcing, authoring workflow and reviewers ([OQ-008](../decisions/open-questions.md#oq-008), [OQ-009](../decisions/open-questions.md#oq-009)).
