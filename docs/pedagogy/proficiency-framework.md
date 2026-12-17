# Proficiency Framework

Status: Draft, revised after Architectural Review 01 (proposed). Canonical definition of proficiency dimensions and estimate requirements. Operational evidence requirements: [assessment-and-evidence](../research/assessment-and-evidence.md). No schema or algorithm is defined here.

## Dimensions (requirement)

The nine dimensions are retained and organized in three groups. Each is measured separately.

| Group | Dimensions |
|---|---|
| **A. Linguistic knowledge** | Vocabulary; Grammar |
| **B. Language skills** | Reading; Listening; Writing; Speaking |
| **C. Performance and communicative competence** | Pronunciation; Fluency; Pragmatic competence |

Whether the nine are the final set, and how they interrelate (for example fluency across skills), is open ([OQ-006](../decisions/open-questions.md#oq-006)).

## Requirements on the proficiency model

1. **Assessment modes, not stages.** Recognition, recall and contextual application are separate **assessment modes**. They are not mandatory sequential learner states: a learner need not pass through recognition before recall or application ([rationale](learning-model.md#why-recognition-recall-and-application-are-assessed-separately)).
2. **Perception and production are distinguishable.** For example, hearing a contrast is recorded separately from producing it; likewise reading versus writing a form.
3. **Finer-grained subskills.** Each dimension must be able to hold subskills (for example particular grammar structures or phonemic contrasts). The set of subskills is language-specific content ([language-specific-requirements](language-specific-requirements.md)).
4. **Knowledge, performance and confidence stay distinct.** What a learner is estimated to know, what they were observed to do, and how confident the estimate is are recorded and reported separately.
5. **Insufficient evidence is not weakness.** Missing or sparse evidence is reported as "insufficient evidence", never interpreted as demonstrated weakness.
6. **Composites must not hide weaknesses.** Any composite or overall score is accompanied by, and cannot replace, the per-dimension and per-subskill picture.
7. **Traceability.** Every proficiency estimate can be traced to the evidence that supports it.
8. **Difficulty is not proficiency.** Content difficulty and learner proficiency are separate concepts ([curriculum-design](curriculum-design.md)).

## External reference: CEFR

The CEFR (A1–C2, R20) is an **external proficiency framework** used for reporting. It is not the internal representation of learning, and it is not an evidence level.

Reasons:

- CEFR descriptors are can-do statements about communicative ability. They do not specify items, grammar points or review states.
- A learner is rarely at one level across all dimensions.
- The CEFR is not language-specific; mapping specific vocabulary and grammar to levels needs language-specific work ([language-specific-requirements](language-specific-requirements.md)).
- Internal evidence must be finer-grained than six levels to drive adaptive review.

Requirements:

- Internal estimates can be reported as an approximate CEFR level per dimension.
- Reported CEFR levels are labelled estimates, with the method disclosed.
- The mapping method and its validation are open ([OQ-005](../decisions/open-questions.md#oq-005)).
- Official CEFR certification is not claimed.

## Not proficiency evidence

Streaks, XP, lessons completed, time on task, or exercise completion rate.
