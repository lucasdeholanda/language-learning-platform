# Proficiency Framework

Status: Draft, revised after Architectural Review 01 (proposed). Canonical definition of proficiency dimensions and estimate requirements. Operational evidence requirements: [assessment-and-evidence](../research/assessment-and-evidence.md). No schema or algorithm is defined here.

## Dimensions (requirement)

The nine dimensions are an initial organizing set, not a claim that they are independent, equivalent, or exhaustive.

| Group | Dimensions |
|---|---|
| **A. Linguistic knowledge** | Vocabulary; Grammar |
| **B. Language skills** | Reading; Listening; Writing; Speaking |
| **C. Performance and communicative competence** | Pronunciation; Fluency; Pragmatic competence |

The dimensions provide useful reporting categories. Their boundaries and relationships remain open to validation; for example, fluency can be relevant across multiple language skills. The detailed taxonomy is not fixed by this document.

A **construct** is a specific ability or quality that an assessment intends to measure. Constructs may sit within a dimension or cut across dimensions. A construct may be decomposed into subskills where that distinction is useful and supported by evidence.

Learning items (such as words, collocations, grammatical constructions, and phonemic contrasts) are not themselves proficiency dimensions or constructs. They are content through which particular constructs can be practised and assessed.

## Requirements on the proficiency model

1. **Assessment modes, not stages.** Recognition, recall and contextual application are distinct assessment modes. They are not mandatory sequential learner states: a learner need not pass through recognition before recall or application ([rationale](learning-model.md#why-recognition-recall-and-application-are-assessed-separately)).
2. **Perception and production are distinguishable.** Where relevant, evidence of perceiving or understanding a form is distinguished from evidence of producing it. For example, hearing a phonemic contrast is distinct from producing it; reading a form is distinct from writing it.
3. **Finer-grained subskills.** Dimensions and constructs must support finer-grained subskills where useful, such as particular grammatical structures or phonemic contrasts. The detailed taxonomy and language-specific content remain open ([language-specific-requirements](language-specific-requirements.md)).
4. **Observed performance, estimates and uncertainty.** The learner model distinguishes what was observed on an assessment, what is estimated about the learner's ability, and the uncertainty or confidence associated with that estimate. These are related but not interchangeable.
5. **Insufficient evidence is not weakness.** Missing, sparse, stale or otherwise inadequate evidence is represented as insufficient evidence. It must not be interpreted as demonstrated weakness. The platform must distinguish inconclusive evidence from insufficient evidence: an assessment may produce evidence that does not support a reliable conclusion.
6. **Composites must not hide weaknesses.** Any composite or overall score is accompanied by, and cannot replace, the underlying dimension, construct and subskill evidence.
7. **Traceability.** Every proficiency estimate can be traced to the evidence and assessment conditions that support it.
8. **Difficulty is not proficiency.** Content difficulty and learner proficiency are separate concepts ([curriculum-design](curriculum-design.md)).
9. **Evidence freshness is explicit.** The age and relevance of evidence are represented when interpreting estimates. Older evidence may warrant less confidence, but age alone does not prove that a learner has forgotten something.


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
