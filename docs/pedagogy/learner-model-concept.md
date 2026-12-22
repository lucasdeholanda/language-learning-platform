# Conceptual Learner Model

Status: Approved conceptual model.
Decision: [LLP-DEC-001](../decisions/learner-model.md).
Implementation details: OQ-006b (deferred).

## 1. Purpose

The learner model represents evidence-based estimates of what a
learner knows and can do in a target language.

It is the shared conceptual state used by assessment, instruction,
adaptive review and curriculum progression.

It must represent uncertainty honestly. It must not equate activity,
completion or exposure with proficiency.

## 2. Conceptual structure

The proposed model separates five related concepts:

1. Proficiency dimensions and their relationships.
2. Constructs and cross-cutting abilities being assessed.
3. Subskills and learning items to which evidence may relate.
4. Assessment modes and task conditions.
5. Observed evidence, derived estimates and uncertainty.

These concepts must not be collapsed into one score or one
undifferentiated hierarchy.

### 2.1 Dimensions and cross-cutting constructs

The initial proposed dimensions retain the nine dimensions in the
existing proficiency framework:

- Vocabulary
- Grammar
- Reading
- Listening
- Writing
- Speaking
- Pronunciation
- Fluency
- Pragmatic competence

The existing framework groups them as linguistic knowledge,
language skills, and performance and communicative competence.

The nine dimensions remain provisional under OQ-006. Their
groupings do not establish that all nine are independent or
equivalent kinds of ability.

A dimension is a broad area used to organize and report proficiency.
A construct is the specific ability or characteristic an assessment
intends to measure.

Some constructs may apply across multiple dimensions. Fluency,
for example, may describe performance in speaking, writing, reading
or listening, depending on its definition and assessment context.
Pragmatic competence may likewise be demonstrated through multiple
skills.

The model must be able to represent these relationships without
forcing every cross-cutting construct into a single dimension or
duplicating it as unrelated abilities.

The final taxonomy, including whether a candidate is a dimension,
cross-cutting construct or both in different contexts, remains open.

### 2.2 Subskills and learning items

A subskill is a more specific ability within a dimension or
construct. Examples include understanding a particular grammatical
construction, recognizing a phonemic contrast, or producing a
grammatical form in context.

A learning item is a specific unit of language or content that may
be introduced, practised or assessed. Examples include a word,
collocation, grammatical construction or phonemic contrast.

A learning item is not automatically a proficiency construct or
subskill. Evidence about an item may contribute to an estimate
about one or more relevant subskills and constructs.

Evidence should be traceable at the finest meaningful level
supported by the assessment. The model must not require every
assessment to claim item-level precision when the task only supports
a broader inference.

Subskill and learning-item inventories are curriculum- and
language-specific content, not hard-coded engine concepts.

### 2.3 Assessment modes

Recognition, recall and contextual application are assessment modes,
not sequential learning stages.

A learner may be assessed in any mode without having to pass another
mode first.

Evidence must identify the mode used. A successful recognition task
must not automatically establish recall or communicative application.

Modes describe how evidence about a construct was elicited. They
are not proficiency dimensions.

### 2.4 Perception and production

Perception and production must remain distinguishable where relevant.

Examples include:
- Hearing a phonemic contrast versus producing it.
- Understanding a written form versus writing it.
- Recognizing a grammatical form versus producing it.

This distinction must not force every dimension into an artificial
pair. Its applicability depends on the construct and assessment task.

## 3. Evidence

Evidence represents an observed learner response or performance
under a defined assessment context.

Conceptually, evidence should identify:

- The learner and target language context.
- The assessed construct and relevant dimension or subskill.
- The learning item, where the task supports item-level attribution.
- The assessment mode.
- The task and content version.
- The observed response or performance.
- The scoring method or rubric.
- The result and relevant qualitative observations.
- Relevant task conditions, including assistance or scaffolding.
- The time of observation.

These are conceptual requirements, not a database schema.

Where an assessment contains multiple independently evaluated
responses, the model should preserve response-level observations
when supported by the task. These observations should remain
traceable to their shared assessment attempt. Aggregate task results
must not erase meaningful individual outcomes.

Evidence must be traceable to its originating task and assessment.
Derived estimates must be explainable from the evidence supporting
them.

Practice activity and assessment evidence are distinguishable,
but not mutually exclusive. A practice activity may produce
assessment evidence when it elicits an observable response that
is evaluated against a defined construct.

Activity completion, exposure, time spent or an unobserved
interaction alone is not proficiency evidence.

### 3.1 Evidence quality and validity

Evidence quality is distinct from the result observed. A correct
response does not by itself establish that the task validly measured
the intended ability.

Interpretation should consider, where relevant:

- Construct validity: whether the interpretation of the resulting evidence as a measure of the intended ability is justified.
- Task difficulty and suitability for the learner.
- Scoring reliability and rubric quality.
- Assistance, hints, scaffolding or external resources.
- Familiarity with the task, item or response format.
- Whether performance was independent.
- Whether the task provides enough information to support the
  intended level of inference.

Evidence from a poorly matched or heavily assisted task may still
be useful, but its limitations must remain visible.

Task difficulty and evidence quality must not be silently treated
as learner proficiency.

No particular validity model, scoring method or reliability
threshold is selected here.

## 4. Performance, estimates and uncertainty

Three concepts must remain separate:

**Observed performance:** What the learner demonstrated in a
particular task under particular conditions.

**Estimated knowledge or ability:** What the system infers the
learner can reliably know or do, based on relevant accumulated
evidence.

**Estimate uncertainty:** The uncertainty associated with that
inference, given the quantity, quality, relevance, diversity and
consistency of available evidence.

Uncertainty is not the learner's subjective self-confidence and
is not itself a proficiency dimension or score.

The model must distinguish the estimated ability from how certain
the system is about that estimate. A point estimate without an
indication of its evidential limitations may be misleading.

A single successful response does not automatically establish
durable knowledge. A failed response does not automatically
establish inability.

The representation and calibration of uncertainty remain open.
No numerical confidence scale or statistical method is selected.

## 5. Insufficient evidence

Insufficient evidence is a distinct state, not a low proficiency
value.

A learner with no relevant observations must not be classified as
weak in that skill.

The system must distinguish at least conceptually between:
- Insufficient evidence to form an estimate.
- Evidence available but inconclusive.
- An estimate supported by sufficient evidence, with uncertainty
  still represented.

The thresholds and statistical treatment remain open.

## 6. Combining evidence

Estimates may use multiple observations across tasks and contexts.

However:
- Evidence from unrelated constructs or dimensions must not be
  indiscriminately combined.
- Different assessment modes must remain distinguishable.
- Perception and production evidence must not be silently conflated.
- Task difficulty must remain separate from learner proficiency.
- Evidence quality and assessment conditions must inform interpretation.
- Practice familiarity must be considered.
- Conflicting observations must remain inspectable.
- Item-level evidence must not be treated as proof of broader ability
  without a justified inference.

A composite or overall score, if introduced, must not hide
dimension-level, construct-level or subskill-level weaknesses.

Evidence may support more than one estimate when the task genuinely
assesses multiple constructs, but the relationship and rationale
must be explicit.

No particular statistical model, weighting scheme, decay function,
Bayesian method or aggregation algorithm is selected here.

## 7. Evidence freshness and change over time

Evidence is time-dependent. Older observations may become less
representative of current ability, depending on the construct,
learner and context.

The model must distinguish:

- Evidence becoming less representative because it is old.
- A learner demonstrating a change in ability through later
  assessment.
- A model inferring possible forgetting without new direct evidence.

The passage of time alone is not evidence that a learner has
forgotten something. A reduced estimate based only on age must not
be presented as demonstrated loss of proficiency.

Observation history must remain distinguishable from the current
estimate. New evidence may strengthen, weaken or leave an estimate
unchanged, depending on its quality and relevance.

The treatment of evidence age, forgetting and estimate updates
remains open for detailed design and validation.

## 8. Relationship with other systems

The learner model is shared conceptual state.

Assessment produces evidence and contributes to estimates.
Practice may also produce evidence when it includes an evaluated
response.

Instruction and curriculum progression use relevant estimates
to select appropriate material.

Adaptive review uses relevant evidence and estimates to determine
what may need further retrieval practice.

Feedback explains observed performance and supports learning.

No subsystem should maintain an independent competing
representation of what the learner knows. Subsystems may retain
their own operational state, but it must not contradict the
shared learner model.

## 9. CEFR reporting

CEFR is an external reporting framework, not the internal learner
model.

Any CEFR mapping must be derived from internal evidence, reported as
an estimate, and accompanied by its methodology and limitations.

CEFR levels must not replace finer-grained dimensions, constructs
and subskills.

## 10. Alternatives considered

**Alternative A: One overall proficiency score.**

Advantage: simple reporting.

Disadvantage: conceals uneven abilities and provides insufficient
diagnostic information for adaptation.

**Alternative B: Independent scores for each dimension only.**

Advantage: preserves broad skill separation.

Disadvantage: insufficient granularity for targeted instruction
and adaptive review.

**Alternative C: Evidence-based estimates organized by dimensions,
constructs, subskills and learning items, with assessment modes
and uncertainty represented separately.**

Advantage: supports diagnosis, traceability and adaptation while
preserving distinctions between kinds of evidence.

Disadvantage: greater conceptual and implementation complexity.

Proposal: Alternative C, with carefully controlled aggregation
for learner-facing summaries.

## 11. Open questions

The following remain unresolved:

- Are the nine dimensions the final conceptual set and grouping?
- Which abilities should be dimensions and which should be
  cross-cutting constructs?
- How should cross-dimensional abilities such as fluency be
  represented?
- What is the appropriate minimum granularity of a subskill?
- When does item-level evidence support a broader inference?
- How should evidence from different tasks and assessment modes
  be compared?
- How should task validity and evidence quality affect estimates?
- How should conflicting evidence affect an estimate?
- What constitutes sufficient evidence?
- How should estimate uncertainty be represented and calibrated?
- How should evidence freshness influence estimates?
- Which composites, if any, are pedagogically valid?

These questions must be resolved before implementation details
are finalized.

## 12. Scope boundary

This proposal does not define:

- Database schemas or storage structures.
- APIs or event formats.
- Statistical or machine-learning algorithms.
- Review scheduling algorithms.
- Technology or framework choices.
- CEFR calibration methodology.
- Implementation-specific performance requirements.

These belong to subsequent architectural decisions.

## 13. Decision status

This document records the approved conceptual learner model.

The decision is recorded in
[LLP-DEC-001](../decisions/learner-model.md), which resolves OQ-006
at the conceptual level.

It does not authorize application implementation or resolve OQ-006b.
