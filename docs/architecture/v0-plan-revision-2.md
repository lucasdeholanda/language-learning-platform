# v0 Plan Revision 2 — Architecture and Backlog Review

**Status:** Consolidated design proposal incorporating approved scope decisions D-01–D-07. Remaining architecture, product and implementation details are still subject to their listed gates; this document does not authorize implementation.
**Review basis:** Two independent code/design reviews of the v0 plan, consolidated into one revision.
**Base repository revision:** `7c70b72d00e7e7fa9038053f120625a43eb457c4`
**Decision authority:** ChatGPT is design authority; Lucas is project owner and final approver; Claude is execution agent only.
**Scope:** Design and documentation only. No application implementation is authorized by this document.

## 1. Executive summary

The original v0 direction is worth retaining, but the plan is not implementation-ready. Its overall product direction, initial curriculum approach and backlog structure are reusable. Approved scope decisions are recorded in LLP-DEC-003–009; technology selection and implementation contracts remain pending. The main weaknesses are concentrated in foundational contracts and delivery assumptions:

1. The approved V0 direction is local-first with backend synchronization; detailed identity, privacy, API, sync, conflict and recovery contracts remain prerequisites.
2. Evidence, assessment, proficiency, confidence, and scheduling need precise contracts before implementation.
3. The nine proficiency dimensions must not be presented as assessed when the product has no corresponding assessment workflow.
4. Recognition, recall, and application cannot be forced uniformly onto every skill dimension.
5. Language-agnostic architecture needs explicit language-service boundaries and cross-language contract tests.
6. Productive writing and speaking need an actual submission, rubric, reviewer, and evidence lifecycle.
7. Content authoring, review, validation, release, and runtime consumption need a reproducible pipeline.
8. PWA hosting, offline verification, update compatibility, and rollback need explicit delivery work.
9. The backlog needs smaller foundational tickets, explicit dependencies, and approval gates.

**Recommendation:** retain the product direction, revise the architecture and backlog as described here, and settle the pending owner decisions before implementation.

## 2. Scope and status rules

This document contains both summaries of approved decisions and proposals for unresolved design work. Approved decisions are listed in Section 3 and the decision register in Section 7; their canonical records in `docs/decisions/` control if wording here differs. Other design recommendations remain proposals unless explicitly approved and recorded by Lucas. Use these labels:

- **Requirement:** a product or architectural constraint already present in canonical project documents.
- **Proposal:** a recommended design choice awaiting approval.
- **Open:** a question that cannot be resolved from existing approved requirements.
- **Deferred:** intentionally outside v0; it remains open for future product decisions.
- **Approved:** Lucas has explicitly approved the decision and it is recorded in a canonical decision record. A review, recommendation or ticket specification alone is not approval.
- **Reviewed:** the named review has taken place; this does not by itself mean the proposal is approved.
- **Implementation authorized:** Lucas has separately approved a bounded implementation task or batch; an approved decision does not itself authorize implementation.

The existing repository rule remains in force: architectural decisions require explicit approval and must be recorded in `docs/decisions/`. Until then, they remain open in `docs/decisions/open-questions.md`.

This revision does not authorize implementation, merges, CI runs, automated test sweeps, deployment, or changes to local checkouts.

## 3. Approved scope decisions

The following decisions were explicitly approved by Lucas on 22/12/2026. Their formal records are canonical; this section summarizes their consequences for this proposal.

| Decision | Approved direction | Canonical record |
|---|---|---|
| D-01 | Local-first with backend synchronization for the first usable V0 | [LLP-DEC-003](../decisions/local-first-synchronization.md) |
| D-02 | No disposable POC stack; evaluate and select the intended demo/V0 product foundation | [LLP-DEC-004](../decisions/demo-v0-technology-selection.md) |
| D-03 | Core learning, assessment, evidence preservation, proficiency estimation and scheduling do not require runtime LLM/cloud AI | [LLP-DEC-005](../decisions/runtime-ai-independence.md) |
| D-04 | TTS-first audio in V0; human-sourced recordings are a future direction, not a V0 commitment | [LLP-DEC-006](../decisions/tts-first-audio-scope.md) |
| D-05 | V0 is a deliberately scoped roadmap exception, not phase completion or proof of effectiveness | [LLP-DEC-007](../decisions/v0-roadmap-scope.md) |
| D-06 | Learner-facing estimates must explain evidence, coverage, limitations and what cannot be concluded | [LLP-DEC-008](../decisions/evidence-estimate-transparency.md) |
| D-07 | Schema, linguistic, pedagogical and assessment-validity gates are distinct and applied as relevant | [LLP-DEC-009](../decisions/content-approval-gates.md) |

These approvals establish scope and constraints, not detailed technical designs or implementation authorization. In particular, D-01 does not choose the backend, identity provider, synchronization protocol or conflict algorithm; D-02 does not select a stack; D-03 does not select or prohibit future optional AI providers; D-04 does not select a TTS provider or promise offline synthesis.

## 4. Revised architecture

### 4.1 Dependency boundaries

**Proposal:** organize the application around four principal layers:

```text
Client UI
  -> Application services
       -> Learning domain and engine
       -> Application/domain ports
             <- Local persistence adapter
             <- Backend/API adapter
             <- Synchronization coordinator
             <- Content-release adapter
             <- Media adapter (TTS-first assets)
             <- Clock/scheduling adapter
```

Rules:

1. The learning engine must not depend on React, Dexie, browser APIs, or file serialization.
2. Application services coordinate use cases; they do not independently implement proficiency or scheduling calculations.
3. Local persistence, backend/API access, synchronization, content loading, media, and time are accessed through explicit interfaces. The learning domain must not depend directly on network availability.
4. The UI displays domain results; it does not calculate proficiency, confidence, or review intervals.
5. Runtime content is loaded through a versioned release interface, not arbitrary authoring files scattered through the application.
6. Domain and application logic must be testable without a browser or database.
7. Package dependency direction must be enforced by project structure and tests where practical.

The boundary is more important than the specific libraries. It should allow storage, backend, synchronization and UI changes without rewriting learning logic. Core learning must remain functional when runtime LLM/cloud-AI services are unavailable.

### 4.2 Core domain concepts

Keep these concepts distinct:

| Concept | Meaning |
|---|---|
| Learning item | A teachable or assessable unit, such as a word, grammatical pattern, or pragmatic function |
| Activity | A learner-facing interaction or exercise |
| Assessment specification | Defines what an activity measures and how responses are evaluated |
| Attempt | One learner interaction with an activity |
| Evidence event | A record of an observation or review |
| Proficiency estimate | A derived estimate for a learner and a defined skill dimension |
| Review state | Derived scheduling state for future practice |
| Content release | An immutable, validated, approved collection of content |
| Review record | A human evaluation of a specific productive submission against a specific rubric version |

An attempt does not necessarily provide valid evidence. Evidence is not itself a proficiency estimate.

### 4.3 Evidence event contract

The following is an illustrative contract to make required information concrete. It is not an approved schema:

```ts
type EvidenceEvent = {
  id: string;
  learnerId: string;
  itemId: string;
  activityId: string;

  dimension: SkillDimension;
  assessmentMode: AssessmentMode;
  channel: "perception" | "production";

  outcome: "correct" | "incorrect" | "partial" | "reviewed";
  score?: number;

  occurredAt: string;
  recordedAt: string;

  contentReleaseId: string;
  activityVersion: string;
  assessmentVersion: string;

  attemptId: string;
  contextId?: string;
  independenceGroupId?: string;

  source: "automatic" | "human";
  reviewId?: string;

  validity: "valid" | "invalidated";
  invalidationEventId?: string;
};
```

Before implementation, settle:

- Whether scores are numeric, categorical, or dimension-specific.
- What constitutes an independent observation.
- Whether repeated attempts on the same activity count as independent evidence.
- How partial credit is represented.
- How evidence is corrected or invalidated.
- How imported evidence is identified and deduplicated.
- Which fields are mandatory for each assessment type.
- Whether invalidation is represented as a separate immutable event rather than mutation of an existing record.

**Integrity rule:** do not silently overwrite historical learner evidence. Corrections should preserve history and identify which prior record is superseded or invalidated. Derived estimates and scheduling state must be rebuildable from source records and versioned policies.

### 4.4 Performance, proficiency, and confidence

Keep three separate concepts:

1. **Observed performance:** what the learner did in a particular attempt or assessment.
2. **Proficiency estimate:** the system's interpretation of accumulated valid evidence.
3. **Confidence in the estimate:** how much trust to place in the estimate, given evidence quantity, quality, recency, independence, and consistency.

Do not label a simple average of exercise scores as proficiency. Do not describe confidence as a statistical probability unless calibrated and validated for that interpretation.

**Proposal for v0:** categorical confidence:

| Level | Interpretation |
|---|---|
| Insufficient | Not enough valid evidence to estimate |
| Limited | Some evidence, but narrow or inconsistent |
| Moderate | Several relevant observations with reasonable consistency |
| Strong | Broad, repeated, sufficiently independent evidence |

These labels describe evidence strength, not the probability that a learner is proficient. Aggregation policies must be versioned, and each estimate must be traceable to its policy version and supporting evidence IDs.

Avoid a single generic confidence formula for every dimension. Recognition, human-rated writing, and pronunciation production have different measurement properties.

### 4.5 Dimension and assessment applicability

The nine dimensions remain conceptually available, but a dashboard displaying all nine must not imply that all nine are assessed.

**Initial proposal superseded by the approved [V0-011A — Dimension and Assessment Applicability Contract](v0-011a-dimension-assessment-applicability-contract.md) under LLP-DEC-014.** V0-011A corrects the initial matrix's conflation of assessment mode, dimension/construct and response channel, and records pedagogical/architecture review. Its current capability limits remain binding: writing, speaking, fluency and pronunciation production are not currently supportable. V0-011 implementation remains separately gated.

Proposed initial applicability matrix:

| Dimension | Perception / recognition | Recall | Production / application | Human review |
|---|---|---|---|---|
| Vocabulary | Yes | Yes | Yes | Optional |
| Grammar | Yes | Yes | Yes | For open responses |
| Reading | Reading performance | Not a universal mode | Reading tasks | Usually unnecessary for closed questions |
| Listening | Listening performance | Not a universal mode | Listening tasks | Usually unnecessary for closed questions |
| Writing | Not generally applicable | Not generally applicable | Yes | Yes |
| Speaking | Not generally applicable | Not generally applicable | Yes | Yes |
| Pronunciation | Sound discrimination | Possible | Pronunciation production | Yes for reliable production assessment |
| Fluency | Not generally applicable | Not generally applicable | Yes | Yes |
| Pragmatic competence | Context interpretation | Contextual retrieval | Context-sensitive production | Often |

This matrix requires pedagogical review and architecture review before approval. The final contract must define valid evidence for each dimension and avoid forcing every assessment mode onto every dimension. Pedagogical content decisions remain covered by the standing pre-approval; approval of the architecture applicability contract remains a separate Lucas decision.

Use learner-facing capability statuses:

- **Assessed:** v0 has an actual assessment workflow.
- **Partially assessed:** only specified subskills or task types are supported.
- **Not assessed:** the dimension is not currently measured.

Do not populate unassessed dimensions with estimates derived from unrelated exercise scores.

### 4.6 Language-specific services

The generic learning engine must not contain language-specific conditionals.

**Proposal:** define a language configuration/service boundary for:

- Text normalization.
- Accepted answer variants.
- Tokenization and word boundaries.
- Morphological and inflectional handling.
- Diacritic handling.
- Pronunciation representations.
- Language-specific error categories.
- Audio and text metadata.

The generic engine consumes declared capabilities through interfaces. It must not assume normalization, tokenization, or accepted-answer rules are identical across languages.

Portuguese accent handling is important: normalization must not erase meaningful spelling distinctions.

Testing English and Brazilian Portuguese demonstrates support for two configurations, not universal language agnosticism. A synthetic third configuration should test whether a new language can be added without changing generic engine code. A substantially different writing system should eventually be used as a stronger architecture validation.

### 4.7 Productive assessment and human review

Writing and speaking require a complete review lifecycle, not merely a reviewer-comment field.

Proposed lifecycle:

```text
Not submitted
  -> Submitted
  -> Awaiting review
  -> Reviewed
       -> Evidence accepted
       -> Evidence rejected
  -> (later) Superseded or invalidated
```

Preserve:

- Submission ID and exact submitted content.
- Learner and activity IDs.
- Content release and rubric versions.
- Submission timestamp.
- Reviewer identity and review timestamp.
- Criterion-level ratings.
- Feedback.
- Review status.
- Evidence event generated by the review, if accepted.

A reviewer must evaluate the exact submitted version, not a mutable activity or rubric that may have changed. Rubrics must be explicit. Reviewer consistency should be evaluated; without inter-rater evidence, do not claim scores are reliably comparable across reviewers.

### 4.8 Scheduling policy

The scheduler must be deterministic, versioned, and testable.

Specify before implementation:

- Initial review interval.
- Intervals after success.
- Intervals after failure.
- Treatment of partial answers.
- Repeated failures and relearning.
- Missed and overdue reviews.
- Lapse behavior.
- Time-zone handling.
- Clock abstraction for tests.
- Treatment of invalidated evidence.
- Whether assessment attempts influence review scheduling.

A simple fixed-interval policy is acceptable for v0 if labelled experimental. Do not describe it as scientifically optimal.

The scheduler consumes domain evidence and produces review state. It must not be independently reimplemented in UI components.

## 5. Content and release architecture

### 5.1 Authoring versus runtime

The application must not consume unreviewed authoring material directly.

Proposed pipeline:

```text
Authoring source
  -> Schema validation
  -> Linguistic review
  -> Pedagogical review
  -> Assessment-validity review
  -> Build approved release
  -> Versioned release manifest
  -> Application runtime
```

Approval gates:

- **Schema validation:** structurally valid content.
- **Linguistic review:** correct language, examples, translations, and accepted answers.
- **Pedagogical review:** appropriate instruction, progression, and learning objective.
- **Assessment review:** the activity measures the claimed construct with defensible scoring.

Passing one gate does not imply passing the others.

### 5.2 Authoring format

Options:

| Format | Advantages | Tradeoffs |
|---|---|---|
| JSON | Simple tooling and validation | Verbose for instructional prose |
| YAML | Readable and concise | Parser edge cases and indentation mistakes |
| Markdown plus metadata | Good for human-authored explanations | More complex for structured activities |
| Hybrid | Fits different content types | Requires clear conventions and build tooling |

**Proposal:** prototype a hybrid format: Markdown for longer explanations and instructional prose; structured JSON or YAML for activity definitions, answers, scoring, rubrics, metadata, and relationships. A schema-validated build step produces the canonical runtime format.

Create representative samples for important activity types before approving the format.

### 5.3 Immutable content releases

Every deployed content release should have:

- Unique release ID.
- Versioned schema.
- Source revision or equivalent provenance.
- Build timestamp.
- Content inventory.
- Validation results.
- Linguistic, pedagogical, and assessment approval status.
- Stable item and activity identifiers.
- Individual content versions.
- Release compatibility declaration.

An attempt retains the content and assessment version it used. Updating content must not reinterpret historical attempts or reviews.

### 5.4 Curriculum and assessment material

For each supported learning direction, include at least:

- Instructional reading material.
- Unseen reading assessment material.
- Instructional listening material using TTS-generated audio initially, under LLP-DEC-006.
- Unseen listening assessment material using the same approved TTS-first V0 audio scope, with separate unseen content.
- Vocabulary and grammar activities.
- Productive tasks with a rubric if writing or speaking is claimed as supported.

Short material is acceptable. The important distinction is between material used to teach and material used to assess transfer.

Record who reviewed each item and which approval gates it passed. Confirm qualified reviewer availability before committing to content-review milestones.

## 6. Offline operation, deployment, and updates

### 6.1 Local-first data and synchronization

Separate source-of-truth records from derived estimates, scheduling state and rebuildable caches. The local store must support core study and evidence capture while offline. A backend synchronizes learner state across devices when connectivity is available.

Before implementation, define and approve:
- Stable learner, device, attempt, evidence, review and other syncable-record identities.
- Ownership and authority for each record and derived value.
- Upload/download cursors or equivalent change-tracking semantics.
- Idempotency, retries, duplicate detection and partial-failure behavior.
- Conflict detection and resolution without silent evidence loss or overwrite.
- Correction, invalidation, tombstone, deletion and retention semantics.
- Schema migration, recovery, backup and re-sync behavior.
- Device/server responsibilities for estimates and scheduling.
- Privacy, consent, access control and data minimization under OQ-014.

Manual export/import remains useful for portability and recovery, but it is not a substitute for the approved multi-device synchronization direction. Do not implement synchronization until the detailed contracts and privacy gates are approved.

### 6.2 PWA update integrity

Define app version and content-release compatibility, service-worker update behavior, update activation, active-session behavior, local data migration, interrupted-update recovery and rollback. A session must not unexpectedly switch activity or scoring definitions because a new release activates.

### 6.3 Hosting and release delivery

V0-029 must cover both the hosted PWA and the backend/API/synchronization services required by D-01. Select and approve providers, operational ownership, cost constraints, HTTPS, deployment and rollback procedures. Production-origin verification must cover client and backend behavior, including offline operation, later synchronization, recovery and compatibility.

CI and automatic deployment are not authorized and require separate approval.

## 7. Approved decision register

| Decision | Status | Canonical record |
|---|---|---|
| D-01 — Local-first with backend synchronization | Approved | [LLP-DEC-003](../decisions/local-first-synchronization.md) |
| D-02 — Demo/V0 product-foundation technology evaluation | Approved as decision process; stack selection pending | [LLP-DEC-004](../decisions/demo-v0-technology-selection.md) |
| D-03 — Runtime AI independence for core learning | Approved | [LLP-DEC-005](../decisions/runtime-ai-independence.md) |
| D-04 — TTS-first V0 audio | Approved with stated boundaries | [LLP-DEC-006](../decisions/tts-first-audio-scope.md) |
| D-05 — V0 roadmap exception | Approved | [LLP-DEC-007](../decisions/v0-roadmap-scope.md) |
| D-06 — Evidence and estimate transparency | Approved | [LLP-DEC-008](../decisions/evidence-estimate-transparency.md) |
| D-07 — Separate content approval gates | Approved | [LLP-DEC-009](../decisions/content-approval-gates.md) |

Other proposed design topics are not owner-approved decisions merely because they appear in this plan. Evidence/correction contracts, proficiency aggregation, assessment applicability, authoring/release format, hosting, scheduler policy and productive review remain subject to their own gates. The former conflicting D-08–D-15 labels are retired; use ticket IDs, OQ IDs and canonical decision-record filenames rather than reusing those ambiguous labels.

## 8. Revised backlog

Preserve existing V0-001 through V0-028 identifiers where possible. Split oversized tickets with suffixes rather than silently changing their meaning. Priorities below are proposals: P0 means prerequisite for a credible vertical slice, not necessarily a strict sequential order.

### 8.1 Foundation

| ID | Revised scope | Priority |
|---|---|---|
| V0-001 | Record approved local-first/backend synchronization direction and enumerate detailed contracts | P0 |
| V0-002A | Evaluate and select the intended demo/V0 product technology foundation | P0 |
| V0-002B | Review and approve final architecture and package boundaries after domain/evidence contracts | P0 |
| V0-003A | Define core domain entities and identifiers | P0 |
| V0-003B | Define assessment, attempt, and evidence contracts | P0 |
| V0-003C | Define proficiency, confidence, and aggregation contracts | P0 |
| V0-003D | Define content versioning and release contracts | P0 |
| V0-004 | Define evidence independence, quality, correction, and invalidation rules | P0 |
| V0-005 | Define linguistic, pedagogical, and assessment approval workflows | P0 |
| V0-006 | Establish workspace, package boundaries, and dependency rules | P0 |
| V0-007 | Prototype and approve content authoring format and build pipeline | P0 |
| V0-008 | Implement local source-evidence persistence, backend synchronization and data portability | P0 |
| V0-009 | Implement derived learner state and versioned aggregation | P0 |

### 8.2 Learning engine and assessment

| ID | Revised scope | Priority |
|---|---|---|
| V0-010 | Implement language-service interface and capability declarations | P0 |
| V0-011A | Review and obtain Lucas's approval of the dimension/assessment applicability contract | P0 |
| V0-011 | Implement dimension and assessment-mode applicability model using the approved V0-011A contract | P0 |
| V0-012 | Implement evidence aggregation and proficiency estimates | P0 |
| V0-013 | Implement deterministic, versioned review scheduler | P0 |
| V0-014 | Implement cross-language contract test suite | P0 |
| V0-015 | Establish source provenance and content licensing checks | P1 |
| V0-016 | Create and approve instructional and unseen reading material | P1 |
| V0-017 | Create and approve instructional and unseen listening material | P1 |
| V0-018 | Implement TTS-first audio asset and playback compatibility | P1 |
| V0-019 | Implement productive assessment rubric and scoring model | P1 |
| V0-020 | Implement explicit UI, native, and target language separation | P1 |
| V0-021 | Implement accessibility requirements for learning activities | P1 |
| V0-022 | Implement productive submission and human-review lifecycle | P1 |

### 8.3 Product, release, and verification

| ID | Revised scope | Priority |
|---|---|---|
| V0-023 | Implement dimension coverage and evidence limitations in learner UI | P1 |
| V0-024 | Test release integrity, historical evidence, and review consistency | P1 |
| V0-025 | Implement PWA offline behavior, safe updates and synchronization compatibility | P1 |
| V0-026 | Define pilot privacy, consent, accessibility, and operational safeguards | P1 |
| V0-027 | Conduct a controlled usability and learning-workflow pilot | P2 |
| V0-028 | Maintain canonical architecture, pedagogy, product, and operational documentation | P1 |
| V0-029 | Establish hosted PWA and backend deployment, production verification, recovery and rollback | P0 |

### 8.4 Additional explicit acceptance work

Do not allow these concerns to disappear into vague ticket descriptions:

- Confirm qualified content and assessment reviewers before committing to V0-016/017.
- Record the construct measured, response demand, potential confounds, scoring rules, and accepted alternatives for assessments.
- Demonstrate that derived estimates can be rebuilt from source evidence and policy versions.
- Test that a new language configuration can be added without generic engine modifications.
- Define recording/submission visibility, retention, deletion, and consent before collecting learner data.
- Explain to learners what was measured, what evidence supports a result, and what cannot yet be concluded.

### 8.5 Dependency graph

Proposed hard-dependency structure:

```text
V0-001 Approved sync direction ─┐
V0-002A Technology selection ─────┼-> V0-003A-D contracts
V0-003A-D + G-03 ────────────────┼-> V0-002B Final architecture boundaries
V0-004 Evidence rules ──────────┤
V0-005 Review/approval rules ───┤
V0-006 Package boundaries ──────┘

V0-003A/B/D + V0-004 + V0-006 + approved sync/privacy contracts -> V0-008 Local persistence + backend sync
V0-003 + V0-004 -> V0-009 Derived state
V0-003 + V0-006 -> V0-010 Language services
V0-003A/B + G-03 -> V0-011A Applicability review and Lucas approval
V0-011A + V0-006 -> V0-011 Assessment applicability
V0-007 -> V0-016/017 Content releases
V0-008 + V0-009 + V0-010 + V0-011 -> V0-012 Proficiency engine
V0-012 + V0-004 -> V0-013 Scheduler
V0-010 + V0-011 + V0-012 -> V0-014 Contract tests
V0-005 + V0-019 -> V0-022 Productive review
V0-012 + approved content -> V0-023 Learner UI
V0-008 + V0-007 -> V0-024/025 Release and offline verification
V0-025 + approved client/backend hosting and operations -> V0-029 Hosted PWA + backend
V0-026 -> V0-027 Pilot
```

Classify dependencies explicitly:

- **Hard dependency:** predecessor output is required.
- **Soft dependency:** work can proceed, but final integration depends on the predecessor.
- **Approval gate:** work must not proceed until Lucas approves a specific decision.

Some content authoring and infrastructure exploration can proceed in parallel after their contracts and boundaries are stable.

## 9. Verification and acceptance

### 9.1 Engineering acceptance

The v0 implementation must demonstrate:

- A learner can complete a supported activity offline after initial installation.
- Attempts and valid evidence survive application restarts.
- Evidence corrections preserve historical records.
- Proficiency estimates can be reconstructed from evidence and a known aggregation-policy version.
- Scheduling is deterministic under a controlled clock.
- Content releases are validated and identifiable.
- Updating content does not reinterpret historical attempts.
- The same learning-engine contracts work across supported language configurations.
- A hosted production build passes offline installation, reload, and learning-session tests.
- Backup/export and recovery behavior are documented and tested.

### 9.2 Pedagogical acceptance

The v0 must demonstrate:

- Every supported activity has a documented learning objective.
- Every assessment identifies what it measures.
- Instructional material is distinct from unseen assessment material.
- Accepted answers and scoring rules have been reviewed.
- Productive responses follow the defined review lifecycle.
- Every displayed proficiency result has traceable supporting evidence.
- Unassessed dimensions are explicitly identified as unassessed.
- Confidence labels do not imply unsupported statistical precision.

Technical correctness and educational validity are separate acceptance dimensions. Passing automated tests does not prove pedagogical validity.

### 9.3 Product acceptance

A learner must be able to:

1. Configure languages relevant to their learning direction.
2. Understand what they are learning and why.
3. Complete supported activities.
4. Receive feedback appropriate to the activity.
5. See what has been assessed and what has not.
6. Understand why an item is scheduled for review.
7. Continue a supported learning session offline.
8. Recover their data using the approved backup procedure.

### 9.4 Claims v0 must not make without further validation

- Reliable CEFR-level proficiency certification.
- Statistically calibrated confidence.
- Comprehensive assessment of all nine dimensions.
- Automatic assessment of productive speaking and writing.
- Scientifically optimal spaced repetition.
- Universal language agnosticism.
- Multi-device synchronization before it is verified end-to-end.
- Proven learning effectiveness from a small usability pilot.

Limitations should be visible in the product and documentation.

### 9.5 Definition of Done

Each implementation ticket must include applicable items:

| Area | Acceptance requirement |
|---|---|
| Design | Relevant approved contracts and decisions exist |
| Implementation | Code respects package and dependency boundaries |
| Validation | Runtime inputs and persisted data are validated |
| Testing | Unit, integration, and contract tests cover behavior |
| Regression | Existing supported directions remain functional |
| Data integrity | No silent loss or reinterpretation of learner evidence |
| Accessibility | Applicable keyboard, screen-reader, and media requirements pass |
| Documentation | Canonical documentation is updated |
| Verification | Exact commands, environment, outputs, and exit codes are recorded |
| Approval | Lucas approves the deliverable before the next gated task |

### 9.6 Verification cases that need explicit coverage

- Cross-direction answer variants, case, diacritics, inflection, and normalization.
- Distinct pronunciation perception and production paths.
- Accepted alternative answers and partial credit.
- Repeated attempts and evidence independence.
- Invalidated evidence and estimate reconstruction.
- Rubric version changes after a submission.
- Reviewer identity and review-history integrity.
- Content release changes during an active session.
- Interrupted PWA updates and rollback.
- Offline persistence and recovery.
- Accessibility behavior at activity level.
- Synthetic third-language configuration.

## 10. Risks and delivery sequence

### 10.1 Principal risks

| Risk | Consequence | Required mitigation |
|---|---|---|
| Detailed sync contracts left ambiguous | Data model and persistence may need substantial rework | Define identity, evidence, API, conflict, privacy and recovery contracts before sync implementation |
| Evidence contract underspecified | Unreliable learner estimates | Define event, independence, validity, and provenance |
| Confidence overstated | Misleading learner feedback | Categorical evidence-strength labels; validate before statistical claims |
| Dimensions displayed without assessment | False impression of proficiency coverage | Capability status per dimension |
| Generic modes forced onto all dimensions | Invalid assessment semantics | Dimension-specific applicability contract |
| Language logic leaks into engine | Expensive future language expansion | Service boundary and contract tests |
| No qualified reviewers | Productive assessment/content blocked | Confirm reviewers before committing the relevant tickets |
| Content versions mutable | Historical evidence changes meaning | Immutable release and assessment versions |
| PWA update breaks sessions/data | Lost work or inconsistent scoring | Compatibility, migration, and rollback tests |
| No hosted verification | Offline claims only tested in development | V0-029 hosted-origin acceptance |
| Pilot collects sensitive data without safeguards | Privacy and trust failure | V0-026 before V0-027 |

### 10.2 Recommended delivery sequence

| Stage | Focus | Exit condition |
|---|---|---|
| 0 | Decisions and domain contracts | Sync scope, evidence, assessment, language, and release contracts approved |
| 1 | Architecture skeleton | Package boundaries and persistence interfaces validated |
| 2 | First learning-engine vertical slice | One complete activity produces traceable evidence and a defensible estimate |
| 3 | Second language configuration | Generic engine works without language-specific engine changes |
| 4 | Scheduling and unseen assessments | Assessment and review behavior works with independently authored material |
| 5 | Productive assessment | Submission, review, rubric, and accepted-evidence lifecycle works |
| 6 | Hosted PWA | Installation, offline use, update compatibility, and recovery verified |
| 7 | Controlled pilot | Approved protocol, safeguards, and pilot observations completed |

The first vertical slice should be narrow. It should prove the approved local-first/backend architecture, including an offline evidence write followed by safe synchronization, rather than attempt to implement every dimension. Vocabulary and grammar activities supporting recognition and production are a reasonable starting point; reading and listening follow. Writing and speaking should follow only after the review workflow is functional.

## 11. Canonical documentation ownership

Avoid copying the same canonical facts into multiple documents. Use this ownership model:

| Subject | Canonical home |
|---|---|
| Product goals and constraints | `docs/vision/` and `docs/product/requirements.md` |
| Pedagogical constructs and dimensions | `docs/pedagogy/` |
| Research claims and evidence levels | `docs/research/` |
| Approved architecture decisions | `docs/decisions/` |
| Unresolved decisions | `docs/decisions/open-questions.md` |
| Architecture contracts and boundaries | `docs/architecture/` |
| Backlog and delivery sequence | Product roadmap / approved implementation plan |
| Operational verification and deployment | Dedicated implementation/operations documentation |

This revision is the consolidated review proposal. Once approved, promote its decisions into the appropriate canonical documents rather than maintaining competing copies.

## 12. Pending decisions and open questions

The scope decisions D-01–D-07 are approved and recorded in LLP-DEC-003–009. The following details remain open; existing OQ IDs are preserved.

| Pending item | Reference | What is still needed |
|---|---|---|
| Demo/V0 stack selection | OQ-002 / D-02 | Evaluate candidate client, local storage, backend/API, identity integration, synchronization, testing and deployment foundations; Lucas approves the selected stack. |
| Detailed synchronization design | OQ-013 / D-01 | Identity semantics, device/server responsibilities, sync protocol, conflict handling, retries, idempotency, recovery, migration and offline capability boundaries. |
| Privacy and legal requirements | OQ-014 | Data minimization, consent, retention, sharing, deletion, access, portability and legal input before personal-data synchronization. |
| Content authoring and reviewers | OQ-008 / LLP-DEC-016 / V0-007 | Policy is decided and V0-007 is specified; recruit/verify a qualified reviewer, document gate coverage and operationalize the workflow before implementation or release. |
| Content sources and licensing | OQ-009 / LLP-DEC-016 / V0-007 | Prefer original content; verify rights and provenance for every external source/asset before use or distribution. |
| Target language varieties | OQ-012 / LLP-DEC-016 | Initial target varieties decided: broadly understood contemporary en-US and pt-BR; comprehensive regional coverage is not promised. |
| Repository governance and CI | OQ-019 | Branch/review process and separate approval for CI. |
| CEFR mapping | OQ-005 | Mapping method and validation; do not imply certification in V0. |
| Learner-model implementation | OQ-006b | Evidence representation, update, storage and uncertainty details consistent with LLP-DEC-001. |
| Review scheduling | OQ-007 | Approve experimental V0 policy and future validation plan. |
| Optional AI features/providers | OQ-010 | Provider, model, feature, data-flow and fallback decisions; core learning remains independent. |
| TTS implementation details | OQ-015 | Provider/engine, target variety, voice quality, pre-generated versus runtime delivery, offline behavior, caching and fallback. ASR/recording remain unapproved. |
| Effectiveness evaluation | OQ-017 | Study design and external measures. |
| Accessibility and interface language | OQ-018 | Applicable standards and UI language requirements. |
| Hosting and operations | OQ-002 / OQ-004 | Select client/backend hosting, operational owner, costs, backup and rollback. |
| Pilot protocol and reviewer availability | OQ-008 / OQ-011 / OQ-014 / OQ-018 | Recruit qualified reviewers, complete bounded research/content validation, and resolve learner-data privacy, consent, retention, accessibility and pilot safeguards. |

Other deferred items remain deferred: repository license (OQ-001), target platforms outside the selected demo/V0 platform scope (OQ-004), and broader accounts/business model (OQ-016).

### Remaining approval gates

1. Demo/V0 technology evaluation and explicit stack selection.
2. Detailed domain, evidence, assessment, content-version and synchronization contracts.
3. Privacy/legal approval before synchronizing personal learner data.
4. Content authoring, source licensing, reviewer capacity and target varieties.
5. Hosting/operations, accessibility and UX decisions.
6. Bounded implementation authorization from Lucas.

Approved scope decisions do not authorize implementation or close unrelated open questions.

## 13. Review verdict

| Area | Assessment |
|---|---|
| Product direction | Retain |
| Synchronization | Direction approved: local-first with backend sync; detailed contracts remain a prerequisite |
| Demo/V0 technology | Evaluation approach approved; actual stack selection pending |
| Runtime AI | Core learning independence approved; optional AI scope/providers deferred |
| Audio | TTS-first approved; provider and delivery model open |
| Domain and evidence model | Define contracts before implementation |
| Assessment framework | Complete applicability and validity review before implementation |
| Language independence | Strengthen service boundaries and cross-language contracts |
| Curriculum and content | Retain; preserve distinct content approval gates |
| PWA and deployment | Include backend, synchronization, update and recovery verification |
| Backlog | Retain IDs, revise stale scope and dependencies |
| Verification | Expand evidence integrity, sync convergence and pedagogical checks |

**Overall recommendation:** retain the direction and ticket structure, but do not treat the current proposal as implementation-ready. The approved decisions settle scope direction; detailed contracts, privacy requirements, stack selection and owner gates remain prerequisites.

## 14. Next deliverable

The next design work is to reconcile the ticket specifications and canonical requirements with LLP-DEC-003–009, then define the detailed domain, evidence, content-version, synchronization and privacy contracts needed before implementation. The existing DESIGN-REVIEW-03 ticket specification document is the current ticket-level proposal; it is not a future deliverable or implementation authorization.

## 15. Change and verification record

- This document incorporates approved scope decisions D-01–D-07; the remaining architecture and implementation details are proposals or open questions.
- No application code is included.
- No local checkout is modified.
- No CI, GitHub Actions, deployment, or automated test sweep is authorized.
- Decision records and canonical documentation were updated on the review branch only; main was not changed.

## 16. Content self-review and experimental pilot policy

LLP-DEC-016 now includes the owner-approved V0007-SELFREVIEW-APPROVED amendment:

- Lucas may perform and record internal self-review of his own authored content, with role overlap disclosed. This is not independent qualified approval and does not satisfy required linguistic, pedagogical or assessment-validity gates.
- Self-reviewed-only content is experimental. It may be considered only for a bounded, closed pilot with explicit learner disclosure and applicable privacy, consent, accessibility and operational safeguards. It is not eligible for normal release, public launch or general distribution; experimental status is not a gate pass or waiver.
- Normal release requires every applicable qualified gate to pass on the exact content version, with the reviewer other than the author, in addition to rights clearance and all other release checks.
- The first experimental batch is approved for **en-US target**: Brazilian Portuguese speakers learning American English (LLP-DEC-017). Its target-language content is limited to en-US. This does not authorize pt-BR-target content, establish Lucas's pedagogical or assessment-validity qualifications, or satisfy independent-review requirements. Record Lucas's self-reported mixed but predominantly American exposure as contextual evidence only; it does not verify en-US competence. Assess any gate-specific competence separately.
- The external-review requirement remains in force before any normal release. English-language qualification does not imply pt-BR qualification, nor does language competence alone establish pedagogical or assessment-validity competence.

**Outstanding owner input:** select the first experimental batch's language direction after deciding which target language Lucas can credibly review. This policy does not establish his qualifications or authorize normal release, public distribution, or personal-data synchronization. The closed-pilot route remains subject to V0-026 and other applicable safeguards.


## 17. V0-007 initial author competence and first batch

LLP-V0-007-QUALIFICATION-001 is documented in [v0-007-initial-author-competence-and-batch](v0-007-initial-author-competence-and-batch.md). Lucas self-reports fluent English and informal teaching experience, with no formal teacher training; no certificates or standardized scores were mentioned. No formal pedagogical or language-assessment qualification is established. He reports mixed English-variety exposure, predominantly American, acquired informally through internet content, series, films and songs. This supports en-US as a sensible first-batch target but is not a verified en-US competence level or a teaching qualification; fluency and exposure do not establish pedagogical or assessment-validity competence.

The proposed first objective is a brief, predictable basic-personal-introductions exchange for pt-BR-speaking adults learning en-US. A 36-item planning target is proposed within the approved 30–50 range, with a mix of contextual models, comprehension, phrase retrieval, controlled production, and integrated mini-dialogues. This is a bounded content proposal, not a CEFR-level certification, validated curriculum claim, content approval, implementation authorization, or pilot authorization.

Self-review remains internal and cannot satisfy independent linguistic, pedagogical, or assessment-validity gates. Self-reviewed-only material remains subject to the closed-pilot boundary and safeguards in LLP-DEC-016/V0-026. Independent review and all other V0-005/V0-007 prerequisites remain mandatory for normal release.


## 18. A1-01 first-batch content design

The first experimental content objective and 36-item blueprint are documented in [A1-01 — Basic Personal Introductions](../pedagogy/a1-01-basic-personal-introductions-batch-design.md). It is scoped to adult pt-BR speakers learning en-US and progresses from short model exchanges through comprehension, phrase retrieval, controlled construction and integrated mini-dialogues.

Lucas reports mixed English-variety exposure, predominantly American, acquired informally through internet content, series, films and songs. This supports the en-US target but is not a verified competence level or qualification. The A1-01 design now includes an explicit item-level US-usage checklist for the qualified en-US reviewer. The content remains draft and requires independent qualified linguistic, pedagogical and assessment review, plus per-source rights clearance, before normal release. This design does not authorize implementation, a closed pilot, learner-data synchronization, or public distribution.


## 13. Current approved-decision reconciliation (31/12/2026)

**Authority:** This section supersedes conflicting status statements, assumptions, proposed gates and roadmap descriptions in Sections 1–12. Earlier text is retained as the historical design/review baseline, not as the current decision register. The canonical records in `docs/decisions/` control.

### 13.1 Current product and delivery decisions

| Area | Current approved baseline | Canonical decision |
|---|---|---|
| Roadmap/MVP | Five product phases. MVP is one complete representative A1 journey with multiple exercise types, deterministic feedback, pre-generated audio, progress persistence and synchronization. | [DEC-021](../decisions/five-phase-roadmap-and-mvp.md) |
| AI tutor | Deferred until first tester feedback identifies a concrete educational problem; requires a separate evidence-based decision. This gate is specific to the AI tutor. | [DEC-021](../decisions/five-phase-roadmap-and-mvp.md) |
| Hosting | R$0 is development-only. External testers require one small paid VPS; Fastify serves PWA and connects to PostgreSQL on the same origin. Manual deployment; no CI. | [DEC-022](../decisions/hosting-and-runtime-topology.md) |
| Privacy/pilot | OQ-014 remains a hard gate before real learner data. Four-week pilot follows the approved safeguards and separate start authorization. | [DEC-023](../decisions/privacy-and-four-week-pilot.md) |
| Workspace | npm workspaces; packages `sync-protocol` and `sync-client`. | [DEC-024](../decisions/npm-workspaces-and-sync-packages.md) |
| PWA | One explicitly downloaded lesson offline; update only after learner confirmation; Chrome Windows/Android and Safari iOS supported, Firefox best-effort. | [DEC-025](../decisions/pwa-offline-and-browser-support.md) |
| Interface/accessibility | pt-BR UI, English learning content, on-demand Portuguese help, WCAG 2.2 AA. | [DEC-026](../decisions/interface-language-and-accessibility.md) |
| Productive writing | Written production with manual feedback; three qualitative rubric dimensions, whose exact names remain open. | [DEC-027](../decisions/written-production-and-manual-feedback.md) |
| A1-01 | One self-introduction unit; experimental until independent qualified review and rights clearance. | [DEC-028](../decisions/a1-01-experimental-content-scope.md) |
| Provenance/rights | Track external assets individually and original content at item level; use CC0, CC BY, original or explicit permission with manual checks. | [DEC-029](../decisions/content-provenance-and-asset-rights.md) |
| Audio | Pre-generated audio; Azure Neural TTS is provisional pending the specified listening test. | [DEC-030](../decisions/pregen-audio-and-provisional-tts-provider.md) |
| Content pipeline | Markdown plus YAML frontmatter and hashed release package. Independent qualified review remains mandatory for normal releases. | [DEC-031](../decisions/markdown-yaml-content-pipeline.md) |
| Scheduler | Fixed 1/3/7/14/30-day schedule; only independent correct recall advances. Failure/reset behavior remains open. | [DEC-032](../decisions/fixed-retrieval-scheduler.md) |
| Language boundary | Minimal static capability boundary; do not infer broad universal language support. | [DEC-033](../decisions/minimal-language-capability-boundary.md) |
| Evidence/proficiency | Minimal append-only evidence; Limited/Moderate/Strong are dimension-level proficiency states. No numeric score or overall CEFR proficiency claim. | [DEC-034](../decisions/minimal-append-only-evidence-and-proficiency.md) |
| Local development/CI | PostgreSQL-only Compose, Fastify on host; CI deferred. | [DEC-035](../decisions/local-compose-and-ci-policy.md) |

### 13.2 Identity and synchronization

[DEC-019](../decisions/identity-and-account-lifecycle.md) is the current identity/account lifecycle decision. The refresh credential is cookie-only (HttpOnly, Secure, SameSite=Strict); the short-lived access token is returned to page memory and sent as Bearer. Do not describe this as all-cookie API authentication or claim that JavaScript never receives a token.

[DEC-022](../decisions/hosting-and-runtime-topology.md) supersedes the Mac/Tailscale beta topology in DEC-018. PowerSync is not the active beta synchronization path; the application-owned Fastify/PostgreSQL protocol is.

The server source has passed the supplied source-level review, including the mutation/entity-type, public-export-route, fail-closed auth, tombstone-feed, refresh, pull/snapshot and logging fixes. Claude reports 336/336 tests passing against throwaway PostgreSQL 18.7; this was not independently reproduced in this review. The server source remains uncommitted and is not authorized for commit by this document. Real-browser PWA integration and cross-tab acceptance remain pending.

### 13.3 Required PWA acceptance gates

The PWA implementation plan must include, as P1 acceptance requirements:

1. Real-browser two-tab refresh test: both tabs remain usable without unintended refresh-family revocation.
2. Browser bootstrap demonstrably passes `navigator.locks` into the storage/sync coordination layer.
3. Without Web Locks, enforce one active app tab; BroadcastChannel alone is insufficient. A second tab must be blocked from writes and sync.
4. Cross-tab storage correctness test.
5. Downloaded lesson remains usable after network loss and reload.
6. Update waits for learner confirmation and cannot discard pending outbox work.
7. Service worker never caches authentication responses.

Storage quota, eviction, private browsing and best-effort `navigator.storage.persist()` behavior must be documented and tested where supported. These are not grounds to silently discard learner work.

### 13.4 Authorization and gate discipline

- Approved design decisions do not authorize application implementation, commits, deployment, CI, pilot activity or personal-data collection.
- OQ-014 remains a hard gate before real learner data, even though the four-week pilot design is approved.
- A1-01 remains an unapproved experimental draft until independent qualified review and rights clearance pass.
- The server source-level PASS does not constitute PWA acceptance or production readiness.
- Historical PowerSync tickets/configuration are archival cleanup, not an active beta acceptance gate.
