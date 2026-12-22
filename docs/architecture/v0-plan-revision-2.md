# v0 Plan Revision 2 — Architecture and Backlog Review

**Status:** Proposal for owner review. Nothing in this document is an approved architecture decision or authorization to implement.
**Review basis:** Two independent code/design reviews of the v0 plan, consolidated into one revision.
**Base repository revision:** `7c70b72d00e7e7fa9038053f120625a43eb457c4`
**Decision authority:** ChatGPT is design authority; Lucas is project owner and final approver; Claude is execution agent only.
**Scope:** Design and documentation only. No application implementation is authorized by this document.

## 1. Executive summary

The original v0 direction is worth retaining, but the plan is not implementation-ready. Its overall product direction, initial curriculum approach, proposed technology family, and backlog structure are reusable. The main weaknesses are concentrated in foundational contracts and delivery assumptions:

1. The proposed local-only POC conflicts with the repository's multi-device synchronization requirement unless explicitly treated as a scoped deviation.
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

This document records proposals, not decisions. Use these labels:

- **Requirement:** a product or architectural constraint already present in canonical project documents.
- **Proposal:** a recommended design choice awaiting approval.
- **Open:** a question that cannot be resolved from existing approved requirements.
- **Deferred:** intentionally outside v0; it remains open for future product decisions.

The existing repository rule remains in force: architectural decisions require explicit approval and must be recorded in `docs/decisions/`. Until then, they remain open in `docs/decisions/open-questions.md`.

This revision does not authorize implementation, merges, CI runs, automated test sweeps, deployment, or changes to local checkouts.

## 3. Decisions and scope proposals

### D-01 — Synchronization scope

**Problem:** the repository's offline-first requirements include preserving learner evidence while offline and synchronizing across devices without silently losing evidence. A local-only design with manual export/import does not satisfy that requirement.

Options:

| Option | Advantages | Costs and limitations |
|---|---|---|
| A. Local-only POC | Lowest cost; fast; simpler privacy and infrastructure | No automatic multi-device synchronization; manual export/import; does not satisfy the full synchronization requirement |
| B. Local-first with backend synchronization | Supports offline use and multiple devices | Requires identity, backend, synchronization, conflict handling, and operational work |

**Proposal:** Option A is acceptable only if v0 is explicitly a single-device learning-engine prototype. Mark the synchronization requirement unmet, retain sync-compatible identifiers and event semantics, and do not claim full offline-first compliance. If the first usable product must work across devices, choose B before implementation. Retrofitting synchronization into a model designed around a single device is a material risk.

**Approval required:** Lucas must select A or B and accept the consequences.

### D-02 — POC technology versus production architecture

**Proposal:** approve a POC-specific stack independently of the long-term production technology decision. A reasonable candidate is TypeScript, React, Vite, pnpm, Dexie/IndexedDB, Zod, Vitest, Playwright, and PWA support.

This is not a production architecture decision. The repository's OQ-002 remains deferred until separately resolved. The POC stack proposal must be labelled as such and must not silently close OQ-002.

### D-03 — Runtime AI boundary

**Proposal for v0:** no runtime LLM dependency and no cloud AI dependency for core learning. This is consistent with the existing principle that core learning must not depend on an LLM.

This is a v0 scope boundary, not a decision about future AI providers or authoring tools.

### D-04 — Speech technology boundary

**Proposal for v0:** support local audio playback. Do not include automatic speech recognition. Optional learner recording is conditional on a defined privacy, retention, access-control, and human-review workflow.

This does not resolve the future speech technology question in OQ-015.

### D-05 — Roadmap exception

**Proposal:** document v0 as a deliberately scoped combination of selected foundations from multiple roadmap phases. Do not represent v0 as completion of those phases or as proof that the adaptive learning approach is effective.

### D-06 — Evidence and estimate transparency

**Proposal:** every learner-facing proficiency result must explain what was measured, what was not measured, which evidence supports the result, the strength and limitations of that evidence, and what cannot yet be concluded.

### D-07 — Content approval gates

**Proposal:** content must pass separate schema, linguistic, pedagogical, and assessment-validity checks as applicable. Passing one gate does not imply passing another.

## 4. Revised architecture

### 4.1 Dependency boundaries

**Proposal:** organize the application around four principal layers:

```text
React UI
  -> Application services
       -> Learning domain and engine
       -> Application/domain ports
             <- Persistence adapter (e.g. Dexie)
             <- Content-release adapter
             <- Media adapter
             <- Clock/scheduling adapter
```

Rules:

1. The learning engine must not depend on React, Dexie, browser APIs, or file serialization.
2. Application services coordinate use cases; they do not independently implement proficiency or scheduling calculations.
3. Persistence, content loading, media, and time are accessed through explicit interfaces.
4. The UI displays domain results; it does not calculate proficiency, confidence, or review intervals.
5. Runtime content is loaded through a versioned release interface, not arbitrary authoring files scattered through the application.
6. Domain and application logic must be testable without a browser or database.
7. Package dependency direction must be enforced by project structure and tests where practical.

The boundary is more important than the specific libraries. It should allow storage and UI changes without rewriting learning logic.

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

This matrix is a proposal and requires pedagogical review. The final contract must define valid evidence for each dimension and avoid forcing every assessment mode onto every dimension.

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
- Instructional listening material.
- Unseen listening assessment material.
- Vocabulary and grammar activities.
- Productive tasks with a rubric if writing or speaking is claimed as supported.

Short material is acceptable. The important distinction is between material used to teach and material used to assess transfer.

Record who reviewed each item and which approval gates it passed. Confirm qualified reviewer availability before committing to content-review milestones.

## 6. Offline operation, deployment, and updates

### 6.1 Local data model

Separate:

1. Immutable source evidence and audit events.
2. Derived proficiency estimates.
3. Derived scheduling state.
4. Rebuildable caches and presentation data.

For local-only v0, export/import must:

- Include a schema version and stable IDs.
- Include evidence and review history.
- Validate the entire import before applying it.
- Detect duplicates.
- Report incompatible versions.
- Never silently discard conflicting records.
- Provide an explicit backup and recovery procedure.

Manual export/import is not automatic multi-device convergence.

### 6.2 PWA update integrity

Define:

- App version and content-release compatibility.
- Service worker update behavior.
- When updates become active.
- Whether an active learning session can finish on its original version.
- How incompatible local data is migrated.
- What happens if an update is interrupted.
- How a previous release can be restored.

A session must not unexpectedly switch activity or scoring definitions because a service worker activated a new release.

### 6.3 Hosting and release delivery

Add an explicit deployment ticket. A development server does not prove that the product works as a hosted PWA.

The v0 deployment should include:

- An explicitly selected static hosting provider.
- HTTPS.
- A versioned production build.
- Manual deployment.
- Verified installation from the hosted origin.
- Offline reload and learning-session tests.
- A documented rollback procedure.

CI and automatic deployment are not authorized by this proposal and require separate approval.

## 7. Revised decision register

The following decisions are proposals, not approvals:

| ID | Decision | Proposed status |
|---|---|---|
| D-01 | Local-only versus backend synchronization | Open; owner decision required |
| D-02 | POC technology stack | Proposed |
| D-03 | Long-term production technology | Deferred |
| D-04 | Runtime AI excluded from v0 | Proposed |
| D-05 | ASR excluded from v0 | Proposed |
| D-06 | Local audio playback | Proposed |
| D-07 | Optional learner recording | Conditional on privacy and review design |
| D-08 | Evidence event and correction model | Proposed |
| D-09 | Proficiency and confidence model | Proposed |
| D-10 | Assessment-mode applicability | Proposed; pedagogical approval required |
| D-11 | Content authoring and release format | Open; sample prototype required |
| D-12 | PWA hosting and release strategy | Proposed |
| D-13 | Scheduler policy | Proposed; experimental |
| D-14 | Productive response review workflow | Proposed |
| D-15 | Content and assessment approval gates | Proposed |

Every eventual decision record should include status (PROPOSED, APPROVED, REJECTED, DEFERRED), context, alternatives, recommendation and rationale, consequences and risks, related open questions, affected tickets, approval owner, and date.

Do not let a proposed ticket description silently become an approved architectural decision.

## 8. Revised backlog

Preserve existing V0-001 through V0-028 identifiers where possible. Split oversized tickets with suffixes rather than silently changing their meaning. Priorities below are proposals: P0 means prerequisite for a credible vertical slice, not necessarily a strict sequential order.

### 8.1 Foundation

| ID | Revised scope | Priority |
|---|---|---|
| V0-001 | Approve synchronization scope and document unmet requirements if local-only | P0 |
| V0-002 | Approve POC architecture boundaries, stack proposal, and decision register | P0 |
| V0-003A | Define core domain entities and identifiers | P0 |
| V0-003B | Define assessment, attempt, and evidence contracts | P0 |
| V0-003C | Define proficiency, confidence, and aggregation contracts | P0 |
| V0-003D | Define content versioning and release contracts | P0 |
| V0-004 | Define evidence independence, quality, correction, and invalidation rules | P0 |
| V0-005 | Define linguistic, pedagogical, and assessment approval workflows | P0 |
| V0-006 | Establish workspace, package boundaries, and dependency rules | P0 |
| V0-007 | Prototype and approve content authoring format and build pipeline | P0 |
| V0-008 | Implement source evidence persistence and data portability | P0 |
| V0-009 | Implement derived learner state and versioned aggregation | P0 |

### 8.2 Learning engine and assessment

| ID | Revised scope | Priority |
|---|---|---|
| V0-010 | Implement language-service interface and capability declarations | P0 |
| V0-011 | Implement dimension and assessment-mode applicability model | P0 |
| V0-012 | Implement evidence aggregation and proficiency estimates | P0 |
| V0-013 | Implement deterministic, versioned review scheduler | P0 |
| V0-014 | Implement cross-language contract test suite | P0 |
| V0-015 | Establish source provenance and content licensing checks | P1 |
| V0-016 | Create and approve instructional and unseen reading material | P1 |
| V0-017 | Create and approve instructional and unseen listening material | P1 |
| V0-018 | Implement audio asset and playback compatibility | P1 |
| V0-019 | Implement productive assessment rubric and scoring model | P1 |
| V0-020 | Implement explicit UI, native, and target language separation | P1 |
| V0-021 | Implement accessibility requirements for learning activities | P1 |
| V0-022 | Implement productive submission and human-review lifecycle | P1 |

### 8.3 Product, release, and verification

| ID | Revised scope | Priority |
|---|---|---|
| V0-023 | Implement dimension coverage and evidence limitations in learner UI | P1 |
| V0-024 | Test release integrity, historical evidence, and review consistency | P1 |
| V0-025 | Implement PWA offline behavior and safe update compatibility | P1 |
| V0-026 | Define pilot privacy, consent, accessibility, and operational safeguards | P1 |
| V0-027 | Conduct a controlled usability and learning-workflow pilot | P2 |
| V0-028 | Maintain canonical architecture, pedagogy, product, and operational documentation | P1 |
| V0-029 | Establish hosted PWA deployment, production verification, and rollback | P0 |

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
V0-001 Sync decision ───────────┐
V0-002 Architecture decision ───┼-> V0-003A-D contracts
V0-004 Evidence rules ──────────┤
V0-005 Review/approval rules ───┤
V0-006 Package boundaries ──────┘

V0-003 + V0-006 -> V0-008 Persistence
V0-003 + V0-004 -> V0-009 Derived state
V0-003 + V0-006 -> V0-010 Language services
V0-003 + V0-005 -> V0-011 Assessment applicability
V0-007 -> V0-016/017 Content releases
V0-008 + V0-009 + V0-010 + V0-011 -> V0-012 Proficiency engine
V0-012 + V0-004 -> V0-013 Scheduler
V0-010 + V0-011 + V0-012 -> V0-014 Contract tests
V0-005 + V0-019 -> V0-022 Productive review
V0-012 + approved content -> V0-023 Learner UI
V0-008 + V0-007 -> V0-024/025 Release and offline verification
V0-025 + hosting decision -> V0-029 Hosted PWA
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
- Multi-device synchronization if Option A is chosen.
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
| Sync scope left ambiguous | Data model may need substantial rework | Approve D-01 before implementation |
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

The first vertical slice should be narrow. It should prove the architecture rather than attempt to implement every dimension. Vocabulary and grammar activities supporting recognition and production are a reasonable starting point; reading and listening follow. Writing and speaking should follow only after the review workflow is functional.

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

The following items remain unresolved. Existing OQ IDs should be preserved; do not silently close or reclassify them merely because this review proposes a v0-specific scope.

| Pending item | Existing reference | What is still needed |
|---|---|---|
| Local-only versus backend synchronization | OQ-013 | Lucas selects Option A or B and accepts the requirement implications |
| POC technology proposal | OQ-002 | Explicit POC-only approval; long-term production technology remains deferred |
| Content authoring and reviewers | OQ-008 | Confirm authors, qualified reviewers, workflow, and ownership |
| Content sources and licensing | OQ-009 | Select permitted sources and verify licensing |
| Target language varieties | OQ-012 | Confirm text, audio, and pronunciation standards |
| Privacy and legal requirements | OQ-014 | Data collection, retention, sharing, deletion, consent, legal input |
| Repository governance and CI | OQ-019 | Branch/review process and separate approval for CI |
| CEFR mapping | OQ-005 | Mapping method and validation; do not imply certification in v0 |
| Learner-model implementation | OQ-006b | Final evidence representation, update, storage, and uncertainty details |
| Review scheduling | OQ-007 | Approve experimental v0 policy and future validation plan |
| Future AI providers | OQ-010 | Runtime v0 exclusion can be approved separately; future providers remain open |
| Speech technology | OQ-015 | ASR exclusion and local playback scope can be approved separately; future speech capability remains open |
| Effectiveness evaluation | OQ-017 | Study design and external measures |
| Accessibility and interface language | OQ-018 | Applicable standards and UI language requirements |
| Hosting provider | Related to OQ-002 / OQ-004 | Select host and deployment constraints for the POC |
| Pilot protocol | Related to OQ-014 / OQ-018 | Eligibility, consent, access, retention, accessibility, and reviewer operations |
| Reviewer availability | Related to OQ-008 / OQ-011 | Confirm qualified linguistic and assessment reviewers before scheduling review-dependent work |

Other deferred items remain deferred: licensing choice (OQ-001), target platforms (OQ-004), and accounts/business model (OQ-016). They should be revisited only when they materially affect the selected POC scope.

### Approval gates

Do not request blanket approval of the entire revision. Use staged approval:

1. **Architecture and scope:** D-01 through D-07.
2. **Learning model:** evidence, proficiency, confidence, and assessment applicability.
3. **Content and delivery:** authoring/release pipeline, productive review, hosting, privacy, and offline update behavior.
4. **Backlog:** approve detailed ticket specifications after the relevant decisions are settled.

A general approval of the direction does not authorize implementation of unresolved assumptions.

## 13. Review verdict

| Area | Assessment |
|---|---|
| Product direction | Retain |
| POC technology | Reasonable proposal; not approved |
| Synchronization | Requires explicit scope decision |
| Domain and evidence model | Redesign before implementation |
| Assessment framework | Redesign before implementation |
| Language independence | Strengthen service boundaries |
| Curriculum | Retain and add unseen assessment material |
| Content governance | Strengthen approval and release pipeline |
| Scheduler | Specify policy before implementation |
| PWA and deployment | Add hosting and update requirements |
| Backlog | Retain IDs, split foundations, add dependencies |
| Verification | Expand evidence integrity and pedagogical checks |

**Overall recommendation:** do not discard the original plan. Its direction and much of its ticket structure are reusable. The main issue was treating unresolved domain and pedagogical questions as implementation-ready. This revision addresses them at design level; owner decisions remain the blocker.

## 14. Next deliverable

`DESIGN-REVIEW-03 — Implementation-Ready Ticket Specifications`

That deliverable should turn the revised backlog into exact, independently verifiable tickets with scope, prerequisites, permitted paths, commands, tests, success criteria, and approval gates. It must keep implementation unapproved until Lucas explicitly authorizes it.

## 15. Change and verification record

- This document is a proposal, not an approved architecture decision.
- No application code is included.
- No local checkout is modified.
- No CI, GitHub Actions, deployment, or automated test sweep is authorized.
- Repository changes should be limited to this review record and navigational references unless Lucas separately approves broader canonical-document updates.
