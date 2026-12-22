# V0-003B — Assessment, Attempt and Evidence Contract

Status: **Approved canonical contract — LLP-DEC-012; implementation remains gated by listed dependencies**
Ticket: V0-003B · Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-008, V0-003A; OQ-006b, OQ-013, OQ-014

## 1. Purpose and boundary

Defines semantic contracts for assessment specifications, attempts, response observations and evidence provenance. It is not a database schema, API payload, event serialization, scoring algorithm, UI specification or authorization policy.

## 2. Required distinctions

- **Activity:** learner work; may be instructional, practice or assessment-bearing.
- **Assessment specification:** versioned declaration of what is assessed and how.
- **Attempt:** one execution under recorded conditions.
- **Response observation:** attributable response/performance captured during an attempt.
- **Evidence observation:** response evaluated under a named scoring/rubric method and considered eligible to inform a construct.
- **Attempt outcome:** task-level summary; it does not replace independently meaningful observations.
- **Estimate:** later inference from eligible evidence, never the raw attempt outcome.

Completion, exposure, time-on-task, streaks, XP and unobserved interaction are not proficiency evidence.

## 3. Assessment specification requirements

Each specification version MUST identify:

1. Stable specification ID and immutable version.
2. Activity/content version and release context.
3. Intended constructs, dimensions, and subskills/items only where task granularity supports them.
4. Assessment mode: recognition, recall or contextual application. These are independent modes, not sequential stages.
5. Response channel/modality (e.g. selected response, typed response, or human-evaluated productive response). ASR and learner recording are not approved.
6. Task instructions and conditions affecting interpretation, such as time limits/resources.
7. Scoring/rubric identity and immutable version; scoring authority/method.
8. Expected response structure and accepted variants where relevant; no language-general normalization assumption.
9. Evidence granularity: task-level, response-level or both. Independently evaluated responses remain separately represented.
10. Validity limitations, applicability status and required review references.
11. Provenance, timestamp and status (draft, review-pending, approved, superseded or withdrawn).

A task MUST NOT claim a construct merely because it contains related content; intended inference and evidence path must be explicit.

## 4. Attempt contract

An attempt MUST be attributable to one learner; a device installation or explicitly defined origin; one activity version; exact assessment/rubric versions if applicable; content release/version; stable attempt and idempotency identities; relevant timestamps/time provenance; and language-pair/configuration context.

Lifecycle MUST distinguish at least started, completed, abandoned/interrupted and invalidated. Resume/continuation semantics remain Open. A restarted retry gets a new attempt ID; retransmission of an existing attempt does not.

Offline device time may be inaccurate. Preserve performance-observed time separately from server receipt time and retain enough provenance to interpret both. Server receipt MUST NOT silently replace performance time. Clock reconciliation remains OQ-013.

## 5. Response/evidence observation requirements

Where applicable, each independently meaningful observation preserves:
- stable observation ID and parent attempt ID;
- response ordinal or stable subtask reference;
- exact prompt/content/activity/assessment/rubric versions;
- target construct/dimension/subskill/item references;
- assessment mode and response channel;
- raw response or privacy-approved reference, with explicit omission if not retained;
- normalized/parsed response as a separate derived representation;
- outcome, scoring method/version and evaluator provenance;
- evidence quality/validity separately from correctness;
- hints, scaffolding, retries, examples, external resources or evaluator intervention;
- timestamps and recording origin;
- applicability limitations and correction/invalidation links.

Raw response retention/minimization is subject to OQ-014. If response data is omitted, the record must say so; future re-scoring limitations must be explicit.

## 6. Assistance, retries and ambiguity

- Assistance is contextual evidence and MUST be recorded when it could affect interpretation.
- Hinted/scaffolded responses may be useful but MUST NOT be silently treated as independent unassisted recall.
- Repeated attempts are distinct observations but not automatically statistically independent.
- A post-feedback retry may measure learning/familiarity; do not pool it as equivalent to a first unseen attempt by default.
- Ambiguous, defective or mis-keyed tasks MUST be invalidated/superseded through an auditable record, not silently treated as valid evidence.
- Timeout, skip, technical failure and deliberate wrong response should be distinguished where supported.
- Aggregate scores MUST NOT erase independently evaluated responses.

Exact quality/independence policy belongs to V0-004; scoring thresholds and applicability remain open.

## 7. Provenance and immutability

1. Accepted evidence observations are append-only source facts.
2. Correction, rescoring, invalidation and supersession create linked records preserving original observation and prior interpretation.
3. Each observation identifies origin attempt and exact content, assessment and scoring/rubric versions.
4. Later rubric/answer-key changes do not silently rewrite historical scoring. Re-evaluation is a new linked interpretation with policy/version provenance.
5. Import/sync preserves stable IDs and provenance; duplicate transport is idempotent.
6. Invalid evidence may remain auditable but is excluded from eligible evidence according to explicit policy.
7. If privacy policy prevents retaining response content, omission and resulting interpretive limits are recorded.

## 8. Evidence interpretation

Eligibility is not correctness. Correctness alone does not prove construct validity; an incorrect response does not prove inability. Evidence may support multiple constructs only where the specification and applicability contract justify each mapping. No broad category association may propagate evidence to unrelated dimensions.

V0-011A defines the applicability matrix; V0-004 defines quality, independence and correction policy. This contract does not invent either.

## 9. Synthetic traces

- **Three reading responses:** one attempt, three separately identified observations, optional derived task summary.
- **Hint used:** preserve hint condition and result; eligibility follows approved policy.
- **Defective answer key:** preserve original attempt/observation; append correction/invalidation; any rescoring is a new interpretation.
- **Interrupted offline attempt:** preserve interruption and local provenance; resume only under explicit rule; a new restart is a new attempt; sync retry reuses source IDs.

## 10. Open decisions

Response retention under OQ-014; scoring thresholds/rubric validation/evaluator qualifications; independence and evidence quality (V0-004); resume/timeout/retry/clock policy; applicability matrix (V0-011A); event/API/storage and sync envelope (OQ-013); reviewer workflow (OQ-008).

## 11. Status

Architecture review is recorded in [V0-003A–D independent consistency review](v0-003-contract-consistency-review.md). Approved by Lucas under LLP-DEC-012. Implementation remains blocked by the hard dependencies and owner gates listed in this contract and LLP-ARCH-012. No database/API, scoring engine, real learner-data collection or synchronization behavior is authorized.
