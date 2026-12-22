# V0-011A — Dimension and Assessment Applicability Contract

Work item: LLP-ARCH-017 — V0-011A applicability review
Status: **Approved applicability contract — current capability limits retained; implementation separately gated**
Ticket: V0-011A · Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-006, LLP-DEC-008, LLP-DEC-012, LLP-DEC-014; V0-003A/B/C, V0-004; OQ-005/OQ-006b/OQ-015/OQ-018

## 1. Purpose and scope

Review and refine the proposed dimension/mode applicability matrix so the system does not infer proficiency from unrelated tasks or imply that all nine dimensions are assessed. This is a conceptual applicability contract, not an implementation schema, statistical model, dashboard design or UX decision.

An internal desk review of pedagogical consistency and a separate architecture review are recorded below. This is not external educator/linguist validation. Lucas explicitly approved this applicability contract on 22/12/2026 under LLP-DEC-014; that approval does not imply external educator/linguist validation.

## 2. Essential terminology correction

The initial V0 plan matrix conflates three independent axes:

1. **Dimension/construct:** what ability is being inferred (e.g. reading comprehension, lexical recall, speech intelligibility).
2. **Assessment mode:** how the learner demonstrates knowledge (recognition, recall, contextual application). These are modes, not stages.
3. **Input/response channel:** text input, audio input, selected response, typed response, spoken response, or human-reviewed production.

Human review is a scoring/quality gate, not an assessment mode. Reading/listening are dimensions or task modalities, not modes. A selected-response reading question may assess reading comprehension; it does not thereby assess writing merely because the answer is typed.

## 3. Pedagogical review

Reviewed against LLP-DEC-001, the proficiency framework, learner-model concept and assessment/evidence requirements.

Findings:
- The nine dimensions remain an organizing/reporting set, not proof that every dimension is independently measurable in the current V0.
- Recognition, recall and contextual application must remain distinct and need not be passed sequentially.
- Perception and production must remain distinguishable where relevant; receptive task success cannot establish productive ability.
- A task may support more than one construct only when the task design and validity rationale explicitly justify each inference.
- Activity completion, exposure, time-on-task, streaks and XP are not proficiency evidence.
- A response channel is not automatically a construct: typed multiple-choice answers do not measure writing; hearing TTS does not measure speaking.
- No CEFR mapping, confidence calibration or general statistical model is implied.

## 4. Revised applicability matrix — proposal

Status labels refer to whether a task family can potentially support the named inference when properly designed and validated. They do not assert that the product currently implements or has validated that assessment.

| Dimension / construct family | Recognition | Recall | Contextual application | Channel and scoring conditions | Proposed V0 capability |
|---|---|---|---|---|---|
| Vocabulary | Supported: recognize form/meaning in text or audio | Supported: retrieve form/meaning without answer cue | Supported: choose/use an item in a meaningful context | Text/audio input; selected or typed output. Human review for open productive use where scoring is not deterministic | Partial: closed recognition/recall and bounded contextual tasks; productive nuance remains limited |
| Grammar | Supported: discriminate/identify a form or construction | Supported: retrieve/produce a form under controlled cueing | Supported: interpret or use a construction in context | Text/audio input; selected/typed output. Human review for open production | Partial: controlled tasks and bounded context; free production requires reviewed scoring |
| Reading | Supported: identify explicit meaning/details from an unseen text | Supported: retrieve text meaning/details without answer choices | Supported: infer, integrate or apply meaning to a new question/context | Text input is essential. Selected response may be scored by validated key; open response needs rubric/review. Do not infer writing skill from answer-entry channel | Partial: comprehension task families; unseen material and construct validity required |
| Listening | Supported: identify explicit meaning/details from unseen audio | Supported: retrieve audio meaning/details without answer choices | Supported: infer or apply meaning from audio context | Audio input is essential; V0 audio scope is TTS-first. Selected response may use validated key; open response needs rubric/review | Partial: comprehension task families; audio/variety limitations remain |
| Writing | Not a direct writing-ability measure | Not a direct writing-ability measure | Supported only by actual written production for a defined purpose/audience | Typed/written production; rubric and human review required unless a separately validated method is approved | Not currently supportable until submission, privacy and qualified review workflow are approved |
| Speaking | Not a direct speaking-production measure | Not a direct speaking-production measure | Supported only by actual spoken production in a defined communicative task | Spoken response capture and qualified evaluation required. Learner recording/ASR are not approved by current audio scope | Not currently supportable; no recording/ASR or synchronous human-review channel is approved |
| Pronunciation | Supported for perception: discriminate/identify sound contrasts in audio | Possible for retrieval of phonological form, only with a defensible task | Production inference requires actual speech production | Audio input can assess perception; production needs capture and human evaluation. ASR/recording are not approved | Partial: perception tasks may be possible; production not assessed in V0 |
| Fluency | Recognition/recall alone do not establish fluency | Retrieval speed alone does not establish fluency | Requires sustained performance in a defined modality and context | Must define rate, pausing, continuity and task conditions; speed alone is insufficient. Speech production requires capture/review | Not currently supportable until construct definition and validated task/measurement are approved |
| Pragmatic competence | Supported for interpretation of context/register/function | Contextual retrieval may support narrow subskills | Supported through context-sensitive selection or production | Text/audio scenarios can assess interpretation; open written/spoken production needs review and appropriate channel | Partial: receptive/context-selection tasks; productive pragmatics requires reviewed production workflow |

## 5. Interpretation rules

1. Applicability is declared at the construct/task level, not inferred from broad topic tags.
2. Each assessment specification identifies target construct(s), mode, input channel, response channel, conditions, scoring method and limitations.
3. Recognition evidence does not automatically establish recall or contextual application.
4. Receptive evidence does not automatically establish production, and vice versa.
5. Reading/listening comprehension responses do not automatically create writing/speaking evidence.
6. Vocabulary/grammar exercises do not automatically establish reading/listening/speaking/writing proficiency merely because those skills appear in instructions or response UI.
7. Multi-construct tasks require an explicit validity rationale for each attribution; otherwise attribute only to the narrowest supported construct.
8. Productive writing/speaking evidence requires an approved scoring/review process. Current unapproved recording/ASR capabilities cannot be assumed.
9. A capability status of assessed/partially assessed/not assessed is a product coverage statement, not a learner proficiency estimate.
10. An unassessed dimension has no estimate; do not fill it from unrelated scores or use a low/zero placeholder.

## 6. Architecture review

**Result: PASS WITH CONDITIONS — no internal contradiction found in the revised applicability model.**

Checks performed:
- Terminology separates dimension/construct, assessment mode, and input/response channel.
- The matrix preserves the nine dimensions while explicitly allowing partial or absent V0 coverage.
- The proposal aligns with V0-003B assessment specifications and V0-003C estimate eligibility.
- It depends on V0-004 for validity/quality/independence/correction treatment.
- It does not invent scoring algorithms, numerical thresholds, CEFR mapping, statistical confidence or learner-facing UX.
- It respects LLP-DEC-006's TTS-first boundary and does not assume learner recording or ASR.

Conditions:
- V0-004 must define evidence quality/independence and correction handling before evidence eligibility is implemented.
- V0-005 and OQ-011 must establish qualified review workflow/availability before productive writing evidence is claimed.
- OQ-014 must be resolved before personal response content is collected or synchronized.
- OQ-015 must be resolved before any expansion beyond the approved TTS-first audio scope, including recording/ASR.
- The exact V0 support claims must be reflected in content inventory and UX only after Lucas's UX approval.

## 7. Open questions and limitations

- Exact construct/subskill taxonomy and language-specific operational definitions.
- Whether writing/speaking are intentionally excluded from initial V0 or later supported through a reviewed workflow.
- Whether pronunciation perception tasks are valid for the target variety and item scope.
- Fluency construct definition and validated measures.
- Assessment validity/reliability evidence for each task family.
- CEFR reporting under OQ-005 remains outside this contract.
- Learner-facing coverage and terminology require Lucas's UX decision and OQ-018.

## 8. Status and approval

Pedagogical desk review and architecture review are documented here and in [LLP-ARCH-019](v0-004-v0-011a-v0-005-architecture-review.md): PASS WITH CONDITIONS. Lucas approved the revised applicability contract on 22/12/2026 under [LLP-DEC-014](../decisions/architecture-contract-approvals.md). Current capability limits are explicit: writing, speaking, fluency and pronunciation production are not currently supportable; pronunciation perception may be partially supportable. These are current V0 limits, not permanent product exclusions. No code, schema, scoring method, recording/ASR, dashboard UX or data collection is authorized.