# Assessment and Evidence

Status: Draft, revised after Architectural Review 01 (proposed). Defines requirements for eliciting, recording, interpreting and reporting assessment evidence. The conceptual proficiency model and its distinctions between observed performance, estimated ability and uncertainty are canonical in [proficiency-framework](../pedagogy/proficiency-framework.md#requirements-on-the-proficiency-model) and apply here. Assessment methods, scoring procedures and technology remain open ([OQ-006](../decisions/open-questions.md#oq-006), [OQ-007](../decisions/open-questions.md#oq-007)).

## Principle

Exercise completion, time spent and streaks are activity data, not proficiency evidence. Proficiency claims must come from performance on tasks that elicit the skill.

## Requirements

1. **Construct validity.** An assessment must measure the ability it claims to measure. Each assessment item identifies its target dimension, construct or subskill, and assessment mode. Potential confounds (for example, reading speed in a listening item or translation skill in a vocabulary item) are identified and minimized.
2. **Evidence attribution.** Evidence is attributed to the relevant dimension, construct or subskill and assessment mode ([proficiency-framework](../pedagogy/proficiency-framework.md)). Perception and production evidence remain distinguishable where relevant.
3. **Observed performance and estimates.** The system distinguishes the learner's observed response or performance from the estimate inferred from it. An observed result is not itself a complete statement of the learner's underlying ability.
4. **Uncertainty and evidence sufficiency.** Estimates carry uncertainty or confidence information. The system distinguishes insufficient evidence from demonstrated weakness and from inconclusive evidence. A failed, ambiguous or invalid assessment must not automatically be treated as evidence of inability.
5. **Assessment context and traceability.** Evidence retains the assessment item or task, conditions, scoring method and relevant context needed to interpret it. Estimates can be traced back to their supporting evidence.
6. **Evidence freshness.** The age of evidence is available when interpreting estimates. Older evidence may be less representative of current ability, but age alone does not establish forgetting.
7. **Scoring validity.** Productive skills (speaking and writing) require rubric-based or reviewed scoring. Automated scoring is acceptable only when its agreement with appropriate human judgments has been evaluated ([ai-integration-principles](../architecture/ai-integration-principles.md)).
8. **Practice and assessment separation.** Items used to establish assessment evidence are distinguishable from items used only for practice, so repeated exposure or memorization does not silently inflate proficiency estimates.
9. **CEFR reporting.** CEFR-aligned reporting is derived from internal evidence and labelled as an estimate ([proficiency-framework](../pedagogy/proficiency-framework.md#external-reference-cefr)). The mapping method and its limitations are disclosed.
10. **Difficulty is separate.** Item difficulty is a property of content and is kept separate from learner proficiency ([curriculum-design](../pedagogy/curriculum-design.md)).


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
