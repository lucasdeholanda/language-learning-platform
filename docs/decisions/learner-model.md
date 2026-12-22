# Decision: Conceptual Learner Model

ID: LLP-DEC-001
Status: Approved
Resolves: OQ-006
Date: 21/12/2026

## Context

The platform requires a shared conceptual representation of what a
learner knows and can do in a target language. It must support assessment,
instruction, adaptive review and curriculum progression without treating
activity completion or isolated task performance as durable proficiency.

The proposal is documented in
[learner-model-concept](../pedagogy/learner-model-concept.md).

## Decision

Adopt the evidence-based conceptual learner model described in that
document, subject to the boundaries and deferred questions below.

### 1. Dimensions and constructs

Retain the existing nine dimensions as the initial organizing set:

- Vocabulary
- Grammar
- Reading
- Listening
- Writing
- Speaking
- Pronunciation
- Fluency
- Pragmatic competence

Their existing three groupings remain useful for organization, but do
not imply that all dimensions are independent or equivalent.

Represent cross-cutting constructs explicitly where they apply across
dimensions. Do not force every construct into one dimension or duplicate
it as unrelated abilities.

### 2. Subskills and learning items

Distinguish subskills (specific abilities) from learning items (specific
language or content units).

Learning items are not automatically proficiency constructs. Evidence
may contribute to one or more estimates when the inference is justified.

Use the finest evidence granularity that the assessment genuinely
supports. Do not require item-level attribution when a task only supports
a broader inference.

Inventories of subskills and learning items are language- and
curriculum-specific content, not hard-coded engine concepts.

### 3. Assessment modes and conditions

Recognition, recall and contextual application are assessment modes,
not sequential learning stages or proficiency dimensions.

Perception and production remain distinguishable where relevant.
Evidence must retain its assessment mode and relevant task conditions.

### 4. Evidence and validity

Represent observed responses or performances with traceability to their
assessment task, content version, scoring method and observation context.

Preserve individual response-level observations when independently
evaluated responses are available. Aggregate task results must not erase
meaningful individual outcomes.

Practice activity may produce assessment evidence when it elicits an
observable response evaluated against a defined construct. Completion,
exposure or time spent alone is not proficiency evidence.

Evidence quality and the validity of interpreting evidence must remain
distinct from the observed result. Assistance, task suitability, scoring
reliability, familiarity and independence may affect interpretation.

### 5. Performance, estimates and uncertainty

Keep these concepts separate:

- Observed performance under particular task conditions.
- Estimated knowledge or ability inferred from relevant evidence.
- Uncertainty associated with that estimate.

Uncertainty is not learner self-confidence and is not itself a
proficiency dimension.

A single successful response does not establish durable knowledge.
A failed response does not automatically establish inability.

### 6. Insufficient evidence

Insufficient evidence is distinct from low proficiency.

The model must distinguish insufficient evidence, inconclusive evidence
and estimates supported by sufficient evidence.

### 7. Combining evidence and change over time

Combine observations only where their constructs and assessment contexts
justify the inference.

Keep assessment modes, perception and production, task difficulty,
evidence quality and conflicting observations inspectable.

Distinguish evidence becoming less representative with age from
demonstrated changes in ability. The passage of time alone is not
evidence of forgetting.

Preserve observation history separately from current estimates.

### 8. Shared state and CEFR

The learner model is the shared conceptual state used by assessment,
instruction, adaptive review and curriculum progression. Subsystems must
not maintain competing representations of learner proficiency.

CEFR remains an external reporting framework. Any mapping must derive
from internal evidence and disclose its methodology and limitations.

## Consequences and boundaries

This decision approves the conceptual model, not its implementation.

The following remain open for detailed design and validation:

- Final taxonomy and relationships among dimensions and constructs.
- Minimum useful subskill granularity.
- Statistical treatment of evidence and uncertainty.
- Evidence sufficiency thresholds and calibration.
- Evidence freshness and estimate update methods.
- Valid aggregation and composite scoring.
- CEFR mapping methodology.

OQ-006b remains deferred. No database schema, API, statistical algorithm,
review scheduling method, technology choice or application implementation
is authorized by this decision.

## Approval

Approved by Lucas under the standing authorization for conceptual
pedagogy and language-learning decisions, with explicit authorization
to record and publish this decision.
