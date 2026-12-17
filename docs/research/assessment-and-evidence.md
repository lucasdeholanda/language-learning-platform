# Assessment and Evidence

Status: Draft, revised after Architectural Review 01 (proposed). Defines what the platform must be able to show as evidence of proficiency. Estimate requirements (knowledge vs performance vs confidence, insufficient evidence, composites, traceability) are canonical in [proficiency-framework](../pedagogy/proficiency-framework.md#requirements-on-the-proficiency-model) and apply here. Methods and technology are open ([OQ-006](../decisions/open-questions.md#oq-006), [OQ-007](../decisions/open-questions.md#oq-007)).

## Principle

Exercise completion, time spent and streaks are activity data, not proficiency evidence. Proficiency claims must come from performance on tasks that elicit the skill.

## Requirements

1. **Construct validity.** An assessment exercise must measure the ability it claims to measure. Each assessment item declares its target dimension, subskill and assessment mode, and confounds (for example reading speed in a listening item, or translation skill in a vocabulary item) are identified and minimized.
2. Evidence is attributed to a **dimension** ([proficiency-framework](../pedagogy/proficiency-framework.md)) and an **assessment mode** ([learning-model](../pedagogy/learning-model.md#why-recognition-recall-and-application-are-assessed-separately)); perception and production evidence are kept distinguishable.
3. Each estimate carries confidence, not only a point value.
4. Evidence ages: older evidence counts for less unless re-confirmed.
5. Productive skills (speaking, writing) need rubric-based or reviewed scoring. Automated scoring is acceptable only if its agreement with human raters has been checked ([ai-integration-principles](../architecture/ai-integration-principles.md)).
6. Items used for assessment are distinguished from items used for practice, so scores are not inflated by memorized items.
7. CEFR-aligned reporting is derived from internal evidence and labelled as an estimate ([proficiency-framework](../pedagogy/proficiency-framework.md#external-reference-cefr)).
8. Item difficulty is a property of content, separate from learner proficiency ([curriculum-design](../pedagogy/curriculum-design.md)).

## Evidence types

| Dimension | Example evidence | Notes |
|---|---|---|
| Vocabulary | Delayed recall and in-context use | Depth, not only size |
| Grammar | Accuracy in controlled and free production | Separate explicit knowledge from use |
| Reading | Comprehension of unseen texts at measured difficulty | Reading rate tracked with comprehension |
| Listening | Comprehension of unseen audio at measured speed and accent | Accent range is language-specific |
| Writing | Rubric-scored tasks | Accuracy, range, coherence, task fulfilment |
| Speaking | Rubric-scored recorded tasks | Interaction needs a partner or tutor |
| Pronunciation | Perception tasks and intelligibility of production; targeted contrasts | Intelligibility prioritized over accent |
| Fluency | Speech and reading rate, pausing, automaticity of known items | Distinct from accuracy |
| Pragmatics | Appropriateness of register and function in scenarios | Culture and dialect dependent |

## Open measurement questions

Calibration of item difficulty, placement test design, validity and reliability studies, and reporting to learners are open: [open-questions](../decisions/open-questions.md).
