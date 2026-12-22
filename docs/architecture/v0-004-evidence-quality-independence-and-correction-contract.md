# V0-004 — Evidence Quality, Independence and Correction Contract

Work item: LLP-ARCH-016 — V0-004 evidence policy contract
Status: **Approved architecture contract — implementation remains separately gated**
Ticket: V0-004 · Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-008, LLP-DEC-012, LLP-DEC-014; V0-003A/B/C/D; LLP-ARCH-012; OQ-006b/OQ-013/OQ-014

## 1. Purpose and boundary

Define how assessment observations are classified for validity, quality, independence and correction, without conflating those properties with correctness or inventing a universal numeric quality score. This contract supplies eligibility rules required by V0-003B/C; it does not select a statistical model, calibration threshold, database schema, API, scheduler or UX.

## 2. Core distinctions

| Concept | Meaning | Must not be confused with |
|---|---|---|
| Outcome/correctness | What the response or performance produced under the scoring rule | Construct validity, evidence quality or durable ability |
| Validity | Whether the intended interpretation is justified by the task, construct, conditions and scoring method | Whether the response is correct |
| Evidence quality | How complete, reliable, traceable and interpretable the observation is | A learner proficiency score |
| Independence | Whether an observation provides meaningfully new information rather than repeating or depending on prior exposure/feedback | A different attempt ID or timestamp alone |
| Eligibility | Whether an observation may contribute to a specified inference under a named policy | A universal permanent property of the raw source fact |
| Provenance | Where the observation came from and under which exact versions/conditions | A guarantee that the observation is valid |

An observation can be correct but invalid for the intended construct; incorrect but still valid evidence of performance under the task; high quality but dependent on previous exposure; or retained as a source fact while excluded from a particular estimate.

## 3. Required observation context

Use V0-003B's source observation requirements. Where relevant to interpretation, retain:
- learner, device/origin and stable attempt/observation IDs;
- exact content, activity, assessment, answer-key/rubric and release versions;
- target construct/dimension/subskill and declared assessment mode;
- response channel and whether the response was independently evaluated;
- observed response or privacy-approved reference, with explicit omission where not retained;
- scoring outcome and scoring method/version/evaluator provenance;
- assistance, hint, scaffold, worked example, feedback exposure, retry, external resource and item familiarity context;
- performance-observed time, server-received time and clock/origin provenance;
- technical interruption, timeout, skip, invalidation or correction references.

Missing context must be represented as unknown/not recorded, not silently assumed absent.

## 4. Validity and quality classification

Classifications are policy outputs, not changes to the immutable observation. The initial qualitative categories are:

| Classification | Meaning | Estimate treatment |
|---|---|---|
| Supported | Task and scoring support the declared construct at the stated granularity; material conditions are recorded | Eligible subject to independence/applicability rules |
| Limited | Observation is interpretable but has a known limitation (e.g. assistance, narrow task sample, uncertain clock or partial response) | May contribute only where a named policy permits, with limitation retained |
| Pending review | Ambiguity, scoring dispute, suspected defect or missing critical provenance requires review | Excluded from definitive estimates until disposition |
| Unsupported/invalid | Task does not support the intended inference, is defective, or cannot be interpreted safely | Ineligible for that inference; preserve source and reason |

These labels do not rank learners and are not a numeric quality scale. One observation may be supported for a narrow construct and unsupported for a broader claim. Validity is always relative to a stated intended inference.

Quality review considers, as applicable: construct alignment; task clarity; scoring/rubric reliability; completeness of response and provenance; task difficulty/suitability; response channel; assistance and exposure; technical integrity; and reviewer/evaluator qualification. No single factor automatically decides eligibility in all domains.

## 5. Assistance, exposure and dependence

Record conditions rather than applying a blanket penalty:

- **Unassisted first response:** no recorded hints/feedback/resources before the response; still not automatically independent of prior learning or item exposure.
- **Cue/hint assisted:** preserve the hint type and whether it reveals the answer, narrows choices or merely clarifies instructions. Eligibility depends on the target construct and assessment design.
- **Worked example/feedback exposure:** subsequent same-item or near-transfer performance is not treated as unseen first-attempt evidence by default.
- **Repeated attempt:** each genuine attempt retains its own attempt ID and source observations. Repetition does not imply statistical independence.
- **External resource or translation use:** record when known and relevant; do not infer that absence of a record means no assistance occurred.
- **Item familiarity/practice:** distinguish a repeated item from a new item testing a related construct. The same item may support practice/learning evidence but should not silently count as independent unseen assessment.

An observation is not deleted or merged merely because it is dependent. A policy may down-weight, group, exclude from a particular inference or mark it as limited, but must name and version that policy. V0-004 does not define numeric weights or independence formulas.

## 6. Duplicate and import handling

Transport duplication and semantic repetition are different:

1. Same stable source ID and same canonical payload: treat as idempotent retransmission; retain one authoritative source fact and record transport acknowledgement as needed.
2. Same stable source ID but different payload: treat as an identity conflict; quarantine/reject for explicit reconciliation. Never overwrite the accepted source fact.
3. Different source IDs with matching or near-matching content/timestamps: treat as possible semantic duplicates/dependent attempts, not proven duplicates. Preserve both and evaluate dependence under a named policy.
4. Imported record with missing provenance or conflicting learner/device ownership: pending review or rejected import; never silently attach to a different learner.

Payload hashes may support exact retransmission detection but MUST NOT be used alone to erase separate attempts or responses.

## 7. Correction, invalidation and supersession

Source observations are append-only. A correction changes interpretation through a new linked record; it does not rewrite the original observation.

Required correction record semantics:
- stable correction/review ID and target observation/attempt IDs;
- reason category (e.g. defective item, answer-key error, scoring error, evaluator correction, duplicate transport, import conflict, privacy/retention action);
- actor/reviewer provenance and timestamp;
- prior status and proposed new status;
- exact affected content/assessment/rubric/scoring versions;
- rationale and supporting evidence;
- whether rescoring is required and the new scoring/policy version;
- supersession links and resulting estimate-rebuild requirement.

Correction outcomes may include confirmed, invalidated for a specified inference, rescored under a new version, superseded or unresolved. A withdrawn content version does not automatically invalidate all evidence; impact must be assessed against the affected construct/task and policy.

Derived estimates must be rebuilt or re-derived under a new policy version when eligible inputs change. Preserve prior derivations and explain which evidence was added, excluded or superseded. Never mutate a historical estimate in place without a new derivation record.

## 8. Human review requirements

Human review is required or escalated when:
- productive writing/speaking evidence is claimed and no approved, validated automatic scoring method exists;
- a prompt, answer key, rubric or scoring defect is suspected;
- learner/reviewer disputes or appeals are raised;
- a response is ambiguous or outside accepted answer variants;
- imported identity/provenance conflicts cannot be resolved deterministically;
- a correction could materially change historical estimates or learner-facing claims.

Reviewer qualifications, workflow, availability and release authority remain V0-005/OQ-008/OQ-011. This contract does not claim that reviewers are available or that any content has been reviewed.

## 9. Synthetic decision cases

| Case | Required treatment |
|---|---|
| Same queued write delivered three times with same ID/payload | One authoritative source fact; idempotent acknowledgement |
| Same ID arrives with changed response payload | Conflict; preserve original and quarantine for reconciliation |
| Same item answered again after a hint | Separate attempt/observation; record hint and dependence; no automatic independent-evidence credit |
| New item tests same construct after instruction | Separate evidence; policy considers transfer, exposure and task validity |
| Defective answer key discovered | Preserve response; append correction; mark affected interpretation pending/invalid; rescore only under new version |
| Correct answer on a task that measures the wrong construct | Preserve outcome; unsupported for the claimed construct |
| Productive answer with unvalidated automated score | Do not treat score as accepted proficiency evidence; require approved human review or exclude |
| Offline client clock is implausible | Preserve observed and received times; mark timing limitation; use OQ-013 reconciliation policy |
| Similar imported records with distinct IDs | Preserve both pending duplicate/dependence assessment; do not hash-dedupe |

## 10. Relationship to adjacent contracts

- V0-003A owns identity and source/derived distinctions.
- V0-003B owns assessment/attempt/observation structure and provenance.
- V0-003C consumes eligibility and dependence decisions; it must preserve included/excluded reasons and policy versions.
- V0-003D owns exact content/release version identity; correction does not rewrite historical content.
- V0-011A owns which construct/dimension/mode/channel combinations support which inference.
- OQ-013 owns synchronization idempotency, conflict, retry and reconciliation protocol; this contract states evidence-preservation requirements, not transport implementation.
- OQ-014 owns privacy, retention, consent, deletion and response-content policy.

## 11. Open decisions

Evidence quality/independence policy versions and any calibrated thresholds; response retention under OQ-014; reviewer qualifications and availability under V0-005/OQ-011; construct applicability under V0-011A; identity and clock reconciliation under OQ-013/OQ-016; exact estimate invalidation/rebuild mechanics; appeal and dispute workflow.

## 12. Status

Independent architecture review is recorded in [LLP-ARCH-019](v0-004-v0-011a-v0-005-architecture-review.md): PASS WITH CONDITIONS. Lucas approved this contract on 22/12/2026 under [LLP-DEC-014](../decisions/architecture-contract-approvals.md). No numeric quality score, statistical independence formula, database/API schema, automatic scoring, UX or implementation is selected. V0-004 remains a hard dependency for estimate/evidence-eligibility implementation under LLP-ARCH-012 S-02.