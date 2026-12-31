# DESIGN-REVIEW-03 — Implementation-Ready Ticket Specifications

**Status:** Historical ticket proposal with current decision overlay in Section 13. Sections 1–12 preserve the earlier baseline; where they conflict with Section 13 or canonical LLP-DEC-019–035, the later approved decision controls. These specifications are not implementation authorization.
**Branch:** `design/v0-plan-revision-2`
**Base plan:** [v0 Plan Revision 2](v0-plan-revision-2.md)
**Canonical constraints:** [Product requirements](../product/requirements.md), [offline-first requirements](offline-first-requirements.md), [LLP-DEC-001](../decisions/learner-model.md), [LLP-DEC-002](../decisions/initial-learner-profile.md), [approved decisions LLP-DEC-003–013](../decisions/README.md), [assessment and evidence](../research/assessment-and-evidence.md), [open questions](../decisions/open-questions.md).
**Authority:** ChatGPT authors the design; Lucas approves product, UX and architecture decisions; Claude executes only separately approved, exact handoffs.

---

## 1. Purpose and limits

This document converts the proposed V0-001–V0-029 backlog into reviewable work packages. It defines each ticket's outcome, boundaries, dependencies, decision prerequisites, acceptance criteria and verification evidence. It is intended to make later implementation handoffs precise without disguising unresolved choices as decisions.

It does **not**:
- reopen, alter or replace approved decisions D-01–D-07; those decisions remain binding within their recorded scope;
- select detailed synchronization contracts, hosting, package manager, ORM, identity provider, deployment topology, persistence schema, API serialization, statistical model or scheduler;
- close or reclassify any open question;
- authorize application code, deployment, data collection, CI, GitHub Actions or a pilot;
- approve UX, visual design, interface language or learner-facing claims;
- certify the validity or effectiveness of the learning approach.

A ticket can be specified before its prerequisites are resolved. It cannot be started beyond explicitly permitted discovery/design work until its gates are satisfied.

## 2. Status vocabulary and execution rules

Use these labels in ticket records and implementation PRs:

- **Requirement:** already established by canonical project documents or an approved decision.
- **Proposal:** a recommended approach awaiting Lucas's approval.
- **Open:** unresolved; alternatives or a decision request must be recorded.
- **Deferred:** intentionally outside the approved V0 scope; not silently resolved.
- **Approved:** explicitly approved by Lucas and recorded in the canonical decision register.
- **Blocked:** a required decision, input, reviewer, or predecessor output is missing.

A ticket's inclusion in this document means **specified for review**, not approved for implementation. A ticket is implementation-ready only when its listed prerequisites are satisfied, its approval gates are recorded, and Lucas has authorized that implementation batch.

### 2.1 Shared ticket completion requirements

Unless a ticket explicitly excludes an item, its deliverable must include:

1. A concise statement of what changed and why.
2. Links to the canonical requirement, approved decision and design records it implements.
3. A record of assumptions, alternatives considered and unresolved questions.
4. Tests appropriate to the layer and risk; test names and exact commands.
5. Exact verification environment, command output summary and exit code. Do not claim a check was run if it was not.
6. Evidence that existing supported language directions remain covered where relevant.
7. Data-integrity and migration considerations where persisted learner data is affected.
8. Accessibility and privacy implications where learner interaction or personal data is affected.
9. Documentation updates in the canonical document, not duplicated competing specifications.
10. A clear **verified / partly verified / unverified** status for each acceptance criterion.

No CI or automated test sweep may be triggered without separate explicit approval. Local validation commands may be run only within an approved runner handoff. Do not modify the user's local checkout as part of GPT-authored design work.

### 2.2 Dependency types

- **Hard dependency:** the predecessor's accepted output is necessary before implementation.
- **Soft dependency:** work can proceed independently, but integration or final acceptance depends on the predecessor.
- **Approval gate:** Lucas must explicitly approve a named decision before the gated work starts.
- **External prerequisite:** a qualified reviewer, legal input, content source permission, hosting account or other non-code input is required.

A ticket may have more than one type of dependency. A dependency arrow in the plan does not itself grant permission to start work.

## 3. Approved decisions and remaining gates

Approved decisions LLP-DEC-001–013 are recorded in `docs/decisions/`. The gates below distinguish those settled directions from detailed designs and approvals that remain outstanding.

| Gate | Status / required action | Affected tickets |
|---|---|---|
| G-01 — Synchronization direction (D-01, OQ-013) | **Direction approved:** local-first with backend synchronization. Define stable learner/device/record identity, offline boundaries, API/sync contracts, conflict behavior, idempotency, retries, recovery and migration before implementation. OQ-013 remains open for details. | V0-001, 003A, 003B, 003D, 004, 008, 009, 025, 029 |
| G-02 — Demo/V0 technology foundation (D-02, OQ-002) | **Stack and V0-002B boundaries approved:** LLP-DEC-011/012. The PowerSync evaluation authorization is closed for this beta by LLP-DEC-018/022/035. PowerSync is historical, not an active beta dependency. | V0-002A, V0-002B, V0-006 and sync-dependent tickets |
| G-03 — Evidence and estimate contracts (D-06, OQ-006b) | **V0-003A–D, V0-004 and V0-011A approved** under LLP-DEC-012/014. S-02 remains a hard implementation dependency: the approved contracts must be applied in estimate/evidence-eligibility design and implementation; approval alone does not authorize implementation. | V0-003A–D, 004, 008, 009, 011A, 012, 013, 019, 022–024 |
| G-04 — Assessment applicability | The V0-011A applicability matrix is approved under LLP-DEC-014 with current capability limits: writing, speaking, fluency and pronunciation production are not currently supportable; pronunciation perception may be partially supportable. These are not permanent exclusions. Approval does not authorize V0-011 implementation or learner-facing capability claims without UX approval. | V0-011A, V0-011, 012, 016, 017, 019, 022, 023 |
| G-05 — Authors, reviewers, sources and varieties (OQ-008/009/011/012) | Confirm qualified reviewer availability, permitted source material, licensing and target varieties. | V0-005, 007, 015–019, 022, 027 |
| G-06 — Content approval gates (D-07) | **Governance baseline approved** under LLP-DEC-014: schema, linguistic, pedagogical, assessment-validity and rights checks remain distinct. The workflow is not operational until qualified reviewer availability, rights clearance and release authority are confirmed. | V0-005, 007, 015–017, 024 |
| G-07 — Privacy and legal requirements (OQ-014) | Approve data minimization, consent, retention, deletion, access, sharing and portability with appropriate legal input before personal-data synchronization or collection. | V0-008, 018, 022, 026, 027, 029 |
| G-08 — Accessibility and interface language (OQ-018) | Approve applicable accessibility standard and interface-language requirements; UX decisions remain with Lucas. | V0-020, 021, 023, 027 |
| G-09 — Review scheduling (OQ-007) | Approve a bounded experimental V0 policy and validation plan; do not claim optimality. | V0-003C, 013, 023 |
| G-10 — CEFR mapping (OQ-005) | Approve mapping methodology and validation before reporting CEFR estimates. | V0-012, 023 |
| G-11 — Runtime AI and speech boundaries (D-03/D-04, OQ-010/015) | **Core AI independence and TTS-first direction approved.** Core learning must not require runtime LLM/cloud AI. TTS provider, voice, asset-generation/delivery model and offline behavior remain open. ASR, automated pronunciation scoring and learner recording are not approved. | V0-002A, 017, 018, 026 |
| G-12 — Platform and hosting (OQ-002/004) | **Initial platform approved:** web-first PWA under LLP-DEC-010. Hosting provider, region, operational owner and cost constraints remain open and must be evaluated before hosted deployment. | V0-025, 029 |
| G-13 — Repository governance and CI (OQ-019) | Approve branch/review policy and any CI introduction separately. No CI or automation is authorized here. | Any automation or CI work |
| G-14 — Effectiveness evaluation (OQ-017) | Approve a research protocol and external measures before efficacy claims or an effectiveness study. | V0-027 and public efficacy claims |

**Important distinctions:**
- G-01 approves the direction only; it does not approve a synchronization protocol or permit implementation before the detailed contracts and privacy gate are satisfied.
- G-02 stack selection is recorded in LLP-DEC-011; V0-002B boundaries and V0-003A–D contracts were approved in LLP-DEC-012. V0-004 and V0-011A are approved under LLP-DEC-014; V0-005 is an approved but not yet operational governance baseline. npm workspaces are selected for V0-006. The PowerSync evaluation is authorized, but both local execution phases remain separately approval-gated. No implementation is authorized.
- G-03 does not reopen or replace the conceptual learner model in LLP-DEC-001.
- G-06 approves separate content gate categories, not a named reviewer, release authority or a claim that any current content has passed.
- G-11 does not authorize a TTS provider, runtime cloud synthesis, ASR, recording or optional runtime AI features.
- No UX ticket is approved by the existence of a specification. Learner-facing flows, wording, layout and interaction decisions remain owner-reviewed.

## 4. Ticket catalogue

The following tickets preserve the V0-001–V0-029 identifiers from Revision 2. Scope is deliberately bounded. “Permitted paths” are documentation-level boundaries, not a license to invent implementation paths before G-02 and package boundaries are approved.

### V0-001 — Record approved synchronization scope

**Outcome:** Record the approved local-first/backend synchronization direction and enumerate the detailed contracts required before implementation.

**Scope**
- Record D-01 / LLP-DEC-003 as local-first with backend synchronization.
- Map the offline-first requirements to supported offline capabilities and online-dependent services.
- Identify stable learner, device and syncable-record identity requirements.
- Enumerate detailed sync, conflict, privacy, recovery and migration contracts without inventing their implementation.

**Out of scope:** Implementing synchronization, authentication, backend services, export/import or conflict resolution.

**Dependencies / gates:** D-01 / LLP-DEC-003 approved; OQ-013 remains open for detailed contracts. G-01.

**Permitted paths:** Decision record under `docs/decisions/`; update `docs/decisions/open-questions.md` and affected requirement/architecture links only after approval.

**Acceptance**
- The approved local-first/backend direction and rationale are linked to LLP-DEC-003.
- Offline capability boundaries and cross-device requirements are distinguished.
- Stable identity, evidence integrity, privacy, conflict, retry, recovery and migration contracts are listed as prerequisites.
- OQ-013 remains open for detailed synchronization design.
- No provider, schema, protocol or algorithm is implied.

**Verification:** Compare LLP-DEC-003 against `offline-first-requirements.md` and `requirements.md`; confirm that the direction is recorded and detailed sync requirements remain open. Review for accidental closure of unrelated OQs.

**Failure / block:** No owner selection; ambiguity about what “V0” promises; or a proposal presented as approved.

### V0-002A — Evaluate and select the demo/V0 product technology foundation

**Outcome:** A documented evaluation and Lucas-approved selection of the technology foundation intended for the demo/V0 product, not a disposable POC stack. **Status: selected in LLP-DEC-011 and superseded for the beta by the application-owned Fastify/PostgreSQL path in DEC-018/022/035.**

**Scope**
- Evaluate viable alternatives for client/runtime, UI, local persistence, backend/API, identity integration, synchronization, testing, deployment and maintainability.
- Assess candidates against local-first/backend synchronization, offline study, evidence integrity, privacy, accessibility and approved language-learning constraints.
- State runtime, build, test, storage, packaging, deployment, observability and operational implications.
- Compare tradeoffs, exclusions, migration risks and unresolved long-term operational questions.
- Recommend one coherent technology foundation intended to underpin the demo/V0 and evolve with the product.

**Out of scope:** Final package/dependency boundaries, implementing the stack, creating a repository workspace, selecting providers without Lucas's approval, deciding every long-term operational detail prematurely, or introducing CI.

**Dependencies / gates:** G-02; D-01 / LLP-DEC-003 is a hard architectural constraint. Lucas approved the selection in LLP-DEC-011. The PowerSync acceptance evaluation is closed for this beta; do not run it as a current implementation gate.

**Permitted paths:** Technology evaluation and decision documents under `docs/decisions/` and approved architecture documentation; no application workspace or CI workflow.

**Acceptance**
- Alternatives and tradeoffs are documented against the same approved requirements.
- The recommendation is suitable as the intended demo/V0 product foundation and is not framed as a throwaway prototype.
- Client, local persistence, backend/API and synchronization are evaluated together.
- Lucas approved the initial technology foundation in LLP-DEC-011. The PowerSync path was later superseded for the beta; use the application-owned sync path and current gates in DEC-019/022/035.
- The selected foundation matches LLP-DEC-011; unselected details (package manager, ORM, identity provider, host, region, UI library and CI) remain explicitly open.
- Long-term decisions not needed for the demo/V0 are explicitly deferred rather than guessed.

**Verification:** Cross-check the evaluation against LLP-DEC-003/004, OQ-002, OQ-013, OQ-014 and canonical product/architecture constraints. Ensure no application files or CI workflows were created.

**Failure / block:** Missing owner approval, a stack that assumes local-only operation, unsupported hosting/sync assumptions, or conflation of a recommendation with an approved selection.

### V0-002B — Review and approve final architecture and package boundaries

**Outcome:** An approved architecture-boundary baseline based on the selected V0-002A technology foundation and approved domain/evidence contracts. Approval recorded in LLP-DEC-012.

**Scope**
- Define responsibilities and dependency direction across the learning domain, application services, UI, local persistence, backend/API and synchronization adapters.
- Define package/module boundaries and permitted dependency directions.
- Demonstrate that core learning-domain logic remains independent of UI, browser APIs, persistence providers, backend providers and runtime AI.
- Reconcile boundaries with approved entity, assessment, evidence, estimate and content-version contracts.
- Record tradeoffs, unresolved questions and migration implications.

**Out of scope:** Re-selecting the V0-002A stack, implementing packages, creating application workspace files, or introducing CI.

**Dependencies / gates:** Hard: Lucas-approved V0-002A selection and V0-003A–D contracts; G-03. **Satisfied:** Lucas approved V0-002B under LLP-DEC-012.

**Permitted paths:** Architecture and decision documentation only; no application workspace or CI workflow.

**Acceptance**
- Boundaries are coherent with the selected stack and approved domain/evidence contracts.
- Dependency rules and prohibited dependencies are explicit.
- Implementation details remain constrained by the approved boundaries; open choices are not silently selected.
- V0-002B approval unlocks V0-006 design. V0-006 design and npm workspaces are now approved under LLP-DEC-014; workspace or application implementation remains separately gated.

**Verification:** Trace each boundary to its approved requirement/contract and check for contradictions with D-01–D-07.

**Failure / block:** A boundary that undermines local-first/backend synchronization, violates approved contracts or silently closes an open owner gate.

### V0-003A — Define core domain entities and identifiers

**Outcome:** An approved technology-neutral domain glossary and entity/identity contract.

**Scope**
- Define the meaning and relationships of learner, language pair/configuration, learning item, subskill/construct, activity, assessment specification, attempt, evidence observation, content version/release and review state.
- Distinguish source records from derived state and caches.
- Define identifier stability and reference semantics at a conceptual level.
- Define stable learner identity across devices, distinct device identities, and globally unique/stable IDs for attempts, evidence, reviews, content references and other syncable records.
- Define ownership and lifecycle expectations without selecting an authentication provider or storage schema.
- Map concepts to LLP-DEC-001 without prescribing database tables or serialization.

**Out of scope:** Database schema, API payloads, ORM entities or a final programming-language type system.

**Dependencies / gates:** Hard: V0-001 and V0-002A decisions; G-03. Soft: V0-005.

**Permitted paths:** Canonical architecture/domain-contract document under `docs/architecture/`; update learner-model decision only if an approved conceptual clarification is required.

**Acceptance**
- Every entity has one definition and clear ownership.
- Attempt, evidence, estimate and schedule state are not conflated.
- Learner identity is stable across devices without conflating learner identity with device identity.
- Syncable record IDs are stable, unique within the defined system boundary and suitable for idempotent transfer.
- IDs remain stable across content updates where required.
- The model preserves the conceptual distinctions in LLP-DEC-001.
- Open modeling questions are listed rather than guessed.

**Verification:** Trace every term to canonical pedagogy and assessment documents; check for duplicate or contradictory definitions.

**Failure / block:** Schema or database choices embedded in a supposedly technology-neutral contract; unresolved identity semantics.

### V0-003B — Define assessment, attempt and evidence contracts

**Outcome:** A versioned, implementation-level contract proposal for tasks, attempts, scoring and evidence provenance.

**Scope**
- Define how an assessment declares its target construct/dimension, assessment mode, response channel, task conditions and scoring method.
- Define the relationship between activity, assessment specification, attempt and one or more observations.
- Define required provenance: content/activity/assessment versions, timestamps and relevant context.
- Define response-level versus aggregate evidence requirements.
- Define how assistance, hints, retries and invalid/ambiguous tasks affect interpretation.

**Out of scope:** Final database/API schema, unvalidated scoring algorithms, or treating every practice interaction as proficiency evidence.

**Dependencies / gates:** Hard: V0-003A; G-03 and G-04. Soft: V0-004, V0-005, V0-010.

**Permitted paths:** Canonical assessment/evidence contract under `docs/architecture/`; link from `assessment-and-evidence.md`. Do not rewrite the approved conceptual learner model.

**Acceptance**
- Contract distinguishes activity completion from evaluated response evidence.
- Every evidence-producing assessment identifies what it measures and how.
- Version and provenance fields support later interpretation.
- Response-level observations are retained when independently evaluated responses exist.
- Unsupported or invalid assessments cannot silently create valid proficiency evidence.
- Unresolved fields and semantics are labelled Open.

**Verification:** Trace representative closed-response, reading/listening, and human-reviewed productive tasks through the contract; confirm each required field has a rationale.

**Failure / block:** Generic evidence schema that erases assessment mode, scoring provenance, or task conditions.

### V0-003C — Define proficiency, uncertainty and aggregation contracts

**Outcome:** A reviewable contract for deriving learner estimates from valid evidence, without claiming statistical validity that has not been demonstrated.

**Scope**
- Separate observed performance, estimated ability and uncertainty.
- Define states for insufficient, inconclusive and sufficient evidence.
- Specify traceability from each estimate to supporting evidence and policy version.
- Define how estimates are rebuilt and how changes to aggregation policy are represented.
- Identify which constructs may be combined and which must remain separate.

**Out of scope:** Selecting an unvalidated statistical model, CEFR mapping, or displaying estimates in UX.

**Dependencies / gates:** Hard: V0-003A and V0-003B; G-03. G-10 is required only if CEFR reporting is included.

**Permitted paths:** Canonical learner-state/aggregation contract under `docs/architecture/`; no application implementation.

**Acceptance**
- The contract conforms to LLP-DEC-001.
- Insufficient evidence is never represented as low proficiency.
- Evidence age is distinguishable from demonstrated change in ability.
- Estimates are reproducible from source observations and a named policy version.
- Confidence wording does not imply calibrated probability without validation.
- Every proposed aggregation has a stated construct-validity rationale and limitations.

**Verification:** Work through synthetic examples for no evidence, conflicting evidence, repeated dependent attempts, invalidated evidence and old evidence. Confirm the resulting state is explainable and traceable.

**Failure / block:** Arbitrary numeric confidence, unsupported cross-dimension aggregation, or a hidden statistical assumption.

### V0-003D — Define content versioning and release contracts

**Outcome:** A versioned content/release contract that protects historical attempts and review records.

**Scope**
- Define stable IDs for content, activities, assessments and rubrics.
- Define content version, schema version, release ID and provenance.
- Define compatibility declarations between app, content release and persisted data.
- Define the relationship between authoring source and runtime artifact.
- Define how a correction creates a new version rather than silently rewriting history.

**Out of scope:** Choosing JSON/YAML/Markdown, implementing a build tool, or selecting a hosting provider.

**Dependencies / gates:** Hard: V0-002A and G-02; G-03 for evidence references; G-06 for approval semantics.

**Permitted paths:** Canonical content/release contract under `docs/architecture/`; links from curriculum documentation.

**Acceptance**
- Historical attempts identify the exact content and assessment version used.
- Releases are immutable once published.
- Provenance and validation/approval status are represented.
- Compatibility and migration behavior are explicitly defined or left Open.
- No authoring format or tool is selected without a separate decision.

**Verification:** Describe a content correction after a learner attempt and show that the old attempt remains interpretable.

**Failure / block:** Mutable content references or missing historical version identity.

### V0-004 — Define evidence quality, independence and correction rules

**Outcome:** Rules for deciding whether observations are valid, independent enough for a particular inference, and how mistakes are corrected without erasing history. Approved contract: [V0-004 evidence quality, independence and correction contract](v0-004-evidence-quality-independence-and-correction-contract.md), under LLP-DEC-014. Implementation remains separately gated.

**Scope**
- Define duplicate and dependent observations, repeated attempts, item familiarity, hints and assistance.
- Define evidence quality and validity separately from correctness.
- Define invalidation, supersession, correction and imported-record deduplication requirements.
- Define how derived estimates react to changed evidence.
- Identify cases requiring human review.

**Out of scope:** A universal numeric quality score or a statistical independence formula without validation.

**Dependencies / gates:** Hard: V0-003A/B; G-03. Soft: V0-005 and V0-012.

**Permitted paths:** Evidence policy/contract under `docs/architecture/`; cross-link from assessment-and-evidence.

**Acceptance**
- Validity, quality, independence and outcome are distinct concepts.
- Repeated responses are not automatically treated as independent evidence.
- Historical records are preserved; corrections are auditable.
- Imported duplicates and conflicts have explicit handling.
- Policies are specific enough to test and do not overclaim measurement certainty.

**Verification:** Apply rules to repeated identical questions, hinted responses, ambiguous items, corrected answer keys and duplicate imports.

**Failure / block:** Silent mutation/deletion of evidence or a one-size-fits-all independence rule.

### V0-005 — Define linguistic, pedagogical and assessment review workflow

**Outcome:** An approved governance baseline with distinct quality gates and auditable status: [V0-005 content quality and approval workflow](v0-005-content-quality-and-approval-workflow.md), under LLP-DEC-014. It is not operational until qualified reviewers/availability, rights clearance and release authority are confirmed.

**Scope**
- Define schema, linguistic, pedagogical and assessment-validity review as separate checks.
- Define reviewer qualifications, evidence recorded, revision handling and approval status.
- Define how disagreements, rejected content and expired approvals are handled.
- Identify where native-speaker educators, linguists or assessment specialists are required.
- Confirm realistic reviewer availability before setting delivery commitments.

**Out of scope:** Inventing named reviewers, claiming review has happened, or approving content without evidence.

**Dependencies / gates:** G-05 and G-06; hard prerequisite for release workflow V0-007 and content tickets V0-016/017.

**Permitted paths:** Canonical content governance document under `docs/pedagogy/` or `docs/architecture/`; open-question updates only after owner decisions.

**Acceptance**
- Each gate has purpose, required evidence, pass/fail criteria and responsible role.
- One gate cannot substitute for another.
- Provenance of reviewer and review version is retained.
- Availability and capacity are confirmed or explicitly block dependent milestones.
- No unsupported claim of expert validation is made.

**Verification:** Walk one instructional item and one assessment item through the proposed workflow, including a rejection and revision.

**Failure / block:** No qualified reviewer for a required gate, or a single vague “reviewed” status.

### V0-006 — Establish workspace and package boundaries

**Outcome:** A reviewed workspace/package implementation design and, only after separate authorization, an enforceable workspace. The design deliverable is published in [V0-006 workspace and package boundaries design](v0-006-workspace-and-package-boundaries-design.md).

**Scope**
- Translate the approved architecture into package/module responsibilities.
- Define dependency direction and allowed imports.
- Identify test boundaries and which logic must run without UI, browser or persistence.
- Define repository layout and developer commands after stack approval.
- Define how language-specific services are registered without generic-engine conditionals.

**Out of scope:** Choosing the stack before G-02, adding CI, or creating packages before the design is approved.

**Dependencies / gates:** Hard: approved V0-002B, approved V0-003A and G-02; design baseline and npm workspaces approved under LLP-DEC-012/014. Hard for implementation: a separate Lucas implementation authorization and verified tooling/runtime preflight. Soft: V0-010.

**Permitted paths:** Design documentation now. Workspace/app/configuration paths only after V0-006 design approval and separate implementation authorization. CI/workflow paths remain forbidden unless separately authorized under G-13.

**Acceptance**
- Package responsibilities and dependency rules are documented.
- Generic domain logic has no direct UI/browser/storage dependency.
- Boundary enforcement strategy is specified.
- Local commands are reproducible and documented.
- No CI or unrelated repository governance changes are introduced.

**Verification:** Run the approved formatter, type checker/build and dependency-boundary tests; report exact commands and exit codes. No CI run.

**Failure / block:** Unapproved package/tooling decisions; circular dependencies; unexplained platform coupling; local changes without explicit runner authorization.

### V0-007 — Prototype and approve content authoring/build pipeline

**Outcome:** A small, representative prototype and an approved authoring-to-runtime process.

**Scope**
- Compare candidate authoring formats against actual instructional prose and structured activities.
- Create representative samples for vocabulary, grammar, reading, listening and a productive task if productive support is in V0.
- Validate schemas and generate a versioned runtime artifact.
- Demonstrate error reporting and provenance preservation.
- Integrate the review gates defined in V0-005.

**Out of scope:** Bulk curriculum production, selecting unlicensed corpora, or publishing unreviewed material.

**Dependencies / gates:** Hard: V0-002A, V0-003D, V0-005; G-02, G-05 and G-06. Soft: V0-015.

**Permitted paths:** Approved content samples, schema/build tooling and documentation paths only; exact paths follow V0-006.

**Acceptance**
- Samples cover materially different content structures.
- Invalid content fails with actionable diagnostics.
- Runtime output is deterministic or differences are explained.
- Source provenance, stable IDs and versions survive the build.
- Review status is explicit and cannot be inferred from schema validity.
- Lucas approves the format and pipeline before bulk authoring.

**Verification:** Build valid samples, reject malformed samples, compare repeated build output, and inspect generated release metadata.

**Failure / block:** Format selected from preference without representative samples; unreviewed content enters runtime output.

### V0-008 — Implement source evidence persistence and portability

**Outcome:** Durable local storage and backend synchronization of source learner records, with data portability consistent with LLP-DEC-003 and approved detailed contracts.

**Scope**
- Persist attempts, evidence observations, review records and necessary provenance.
- Validate data on write and import.
- Preserve history and support approved correction/invalidation semantics.
- Implement local-first synchronization only after the detailed identity, evidence, API, conflict, retry, idempotency, privacy and recovery contracts are approved.
- Implement export/import as a portability and recovery capability, not as a substitute for multi-device synchronization.
- Define backup, recovery and schema-version compatibility.

**Out of scope:** Derived proficiency calculations, UI presentation, or synchronization protocol design within this implementation ticket; those contracts must be approved as prerequisites.

**Dependencies / gates:** Hard: V0-001, V0-002A, V0-003A/B/D, V0-004, V0-006 and approved detailed sync/API/privacy contracts; G-01, G-02, G-03, G-07.

**Permitted paths:** Persistence adapter and data-contract paths approved by V0-006; no provider or database assumptions outside V0-002A.

**Acceptance**
- Source records survive restarts and supported offline use.
- Invalid imports are rejected before partial application.
- Duplicate/conflicting records follow approved rules.
- No learner evidence is silently discarded or overwritten.
- Offline source records synchronize across devices according to approved idempotency and conflict rules.
- Export/import behavior supports portability and recovery and is documented.
- Backup, recovery and re-sync have tested procedures.

**Verification:** Persistence round-trip, restart, malformed import, duplicate import, interrupted operation and recovery tests. Multi-device idempotency, conflict/convergence, interrupted transfer and recovery tests are required.

**Failure / block:** Privacy decision absent before personal-data synchronization; sync implementation started without approved detailed contracts; unrecoverable evidence loss or silent conflict resolution.

### V0-009 — Implement derived learner state and versioned aggregation

**Outcome:** Rebuildable derived learner state based on source evidence and approved aggregation policies.

**Scope**
- Implement estimate derivation and materialized state according to V0-003C.
- Record policy version and supporting evidence references.
- Recompute deterministically when source evidence or policy changes.
- Separate derived estimates from source observations and caches.
- Expose domain results through approved application boundaries.

**Out of scope:** New learner-model concepts, CEFR certification, unsupported statistical calibration or UI calculations.

**Dependencies / gates:** Hard: V0-003A–C, V0-004, V0-006, V0-008; G-03. G-10 only if CEFR is included.

**Permitted paths:** Learning-domain and application-service paths approved by V0-006; no UI or storage adapter leakage into the domain.

**Acceptance**
- Rebuilding from the same source evidence and policy version yields the same result.
- Each estimate is traceable to supporting evidence.
- Insufficient and inconclusive evidence remain distinct from low performance.
- Corrections/invalidation trigger correct recomputation without erasing history.
- No unsupported aggregation across unrelated constructs.

**Verification:** Deterministic fixtures for empty, sparse, conflicting, invalidated and sufficient evidence; rebuild and policy-version migration tests.

**Failure / block:** Non-reproducible state, untraceable estimates or unauthorized statistical assumptions.

### V0-010 — Implement language-service interfaces and capabilities

**Outcome:** A generic engine contract that delegates language-dependent behavior to explicit, replaceable language services.

**Scope**
- Define interfaces for text normalization, tokenization/word boundaries, accepted answer variants, morphology/inflection, orthography and pronunciation metadata as required by approved activities.
- Declare capabilities per language configuration rather than assuming every language supports every operation.
- Implement en-US and pt-BR configurations only to the level supported by reviewed requirements.
- Keep pair-specific learner-interference notes in content/configuration, not generic engine conditionals.

**Out of scope:** Claiming universal language agnosticism, automatic linguistic analysis without validated components, or selecting third-party language APIs.

**Dependencies / gates:** Hard: V0-002A, V0-003A, V0-006; G-02 and G-05 for target varieties. Soft: V0-014 and LLP-ARCH-007 research review.

**Permitted paths:** Language-service contracts and approved language configuration/content paths.

**Acceptance**
- Generic engine calls declared interfaces rather than checking language codes in domain logic.
- Unsupported capabilities fail explicitly and safely.
- en-US and pt-BR behavior has reviewed fixtures.
- Accent/diacritic handling preserves meaningful distinctions.
- A synthetic third configuration can be added without modifying generic engine code.

**Verification:** Contract tests for both supported configurations plus synthetic configuration; negative tests for unsupported capabilities.

**Failure / block:** Treating normalization as universal, erasing meaningful accents, or hard-coding language-specific branches into the engine.

### V0-011A — Review and approve dimension and assessment-mode applicability

**Outcome:** An approved applicability matrix defining which assessment modes and task conditions can support each construct and dimension, with explicit current capability limits. Approved contract: [V0-011A dimension and assessment applicability contract](v0-011a-dimension-assessment-applicability-contract.md), under LLP-DEC-014; review is recorded in [LLP-ARCH-019](v0-004-v0-011a-v0-005-architecture-review.md).

**Scope**
- Review the proposed matrix in Section 4.5 of the V0 plan against LLP-DEC-001 and the assessment/evidence requirements.
- Record pedagogical rationale, exceptions, unsupported combinations and evidence limitations.
- Conduct architecture review of the proposed contract, including capability states and prevention of unrelated-score propagation.
- Record the review outcome and the final matrix version in the canonical architecture documentation.

**Out of scope:** Implementing the applicability model, claiming all nine dimensions are assessed, or designing learner-facing dashboard UX.

**Dependencies / gates:** Hard: LLP-DEC-001, V0-003A/B and G-03. ChatGPT performs the architecture review; Lucas is the explicit final approval authority for the applicability contract. Pedagogical content decisions remain within the standing pre-approval.

**Permitted paths:** Canonical architecture/assessment documentation only; no UI or application implementation.

**Acceptance**
- The proposed matrix is reviewed dimension by dimension and assessment mode by assessment mode.
- Each supported, partial, unsupported or conditional combination has a rationale and evidence limitation.
- The architecture review is recorded separately from pedagogical review.
- Lucas explicitly approves the final applicability contract; until then it remains a proposal and V0-011 is blocked.

**Verification:** Trace matrix entries to assessment constructs, response channels and task conditions; verify that no unsupported evidence attribution is authorized.

**Failure / block:** Matrix or capability claims exceed the approved applicability contract, conflate response channel with construct, or imply support for writing, speaking, fluency or pronunciation production without new evidence and owner approval.

### V0-011 — Implement dimension and assessment-mode applicability

**Outcome:** A model that records which assessments can validly support which constructs and dimensions, using the applicability contract approved through V0-011A.

**Scope**
- Encode the Lucas-approved applicability matrix from V0-011A and capability status: assessed, partially assessed or not assessed.
- Distinguish assessment mode, response channel, task conditions and target construct.
- Prevent unsupported evidence attribution and unrelated-score propagation.
- Allow language/curriculum-specific content to declare applicability.

**Out of scope:** Claiming all nine dimensions are assessed; inventing a universal matrix; learner-facing dashboard design.

**Dependencies / gates:** Hard: V0-003A/B, V0-005, V0-006 and V0-011A; G-03, G-04 and G-06.

**Permitted paths:** Domain applicability model and tests; UI paths excluded.

**Acceptance**
- Applicability is explicit and testable.
- Unsupported dimension/mode combinations are rejected or marked non-evidential.
- Partially assessed coverage is represented precisely.
- No estimate is synthesized from unrelated exercise scores.
- Matrix changes are versioned and reviewable.

**Verification:** Positive and negative fixtures for all nine dimensions and each supported assessment mode; tests for unassessed and partially assessed states.

**Failure / block:** A blanket “all modes apply to all dimensions” rule or unapproved claims.

### V0-012 — Implement evidence aggregation and proficiency estimates

**Outcome:** A tested learning-domain service that derives estimates from valid evidence using the approved contracts.

**Scope**
- Apply the approved aggregation policy to relevant evidence.
- Return observed-performance summaries, estimates, uncertainty and limitations as separate outputs.
- Preserve supporting evidence references and policy version.
- Respect applicability and evidence-quality rules.
- Provide a deterministic interface for consumers.

**Out of scope:** CEFR mapping unless G-10 is approved; learner-facing UX; claims of calibration or predictive validity without validation.

**Dependencies / gates:** Hard: V0-008, V0-009, V0-010, V0-011; G-03 and G-04. G-10 only for CEFR output.

**Permitted paths:** Learning-domain aggregation service and contract tests approved by V0-006.

**Acceptance**
- Estimates are reproducible and traceable.
- Invalid or insufficient evidence cannot inflate proficiency.
- Different constructs and assessment modes are not combined without approved rationale.
- Uncertainty semantics match the approved contract.
- No dimension is reported as assessed without a real assessment path.

**Verification:** Golden fixtures, property/invariant tests where appropriate, evidence mutation/rebuild tests and cross-language contract tests.

**Failure / block:** UI or persistence calculates estimates independently; undocumented aggregation or unsupported precision.

### V0-013 — Implement deterministic, versioned review scheduler

**Outcome:** A scheduler implementing an explicitly approved experimental policy.

**Scope**
- Implement the selected policy with a controllable clock.
- Define behavior for success, failure, partial response, overdue review, lapse and relearning.
- Define interaction with invalidated evidence and content versions.
- Record policy version and make outputs reproducible.
- Keep scheduling separate from proficiency estimation.

**Out of scope:** Claiming scientific optimality, silently tuning from user data, or introducing adaptive algorithms not approved.

**Dependencies / gates:** Hard: V0-003C, V0-004, V0-009; G-09 and G-03. Soft: V0-012.

**Permitted paths:** Scheduler domain service and tests approved by V0-006.

**Acceptance**
- Policy and parameters are explicit and versioned.
- Identical inputs and clock produce identical schedules.
- Time-zone and clock behavior are defined.
- Scheduling state is rebuildable or its source of truth is documented.
- Product claims describe it as experimental until evaluated.

**Verification:** Fixed-clock tests for all policy branches, daylight-saving/time-zone boundaries where relevant, overdue and invalidated evidence.

**Failure / block:** No approved policy; hidden time dependencies; “optimal spaced repetition” claims.

### V0-014 — Establish cross-language contract test suite

**Outcome:** A reusable suite demonstrating that language configurations conform to generic engine contracts.

**Scope**
- Test shared domain contracts against en-US and pt-BR.
- Include a synthetic third language configuration to detect language-specific assumptions.
- Include normalization, accepted-answer, tokenization and capability boundary tests where supported.
- Keep pair-specific expected differences explicit.

**Out of scope:** Proving support for all languages or requiring a third production curriculum.

**Dependencies / gates:** Hard: V0-006 and V0-010; soft: V0-011 and V0-012.

**Permitted paths:** Test fixtures and test harness paths approved by V0-006.

**Acceptance**
- Both supported configurations pass the same generic contract suite.
- Differences are explained by declared capabilities/configuration.
- Synthetic configuration requires no generic engine code changes.
- Tests include negative cases and preserve meaningful orthographic distinctions.

**Verification:** Run the exact approved contract-test command and report suite totals, failures and exit code.

**Failure / block:** Tests merely duplicate language-specific implementation logic or assert identical behavior where linguistic differences are meaningful.

### V0-015 — Establish source provenance and licensing controls

**Outcome:** A documented and enforceable process ensuring content sources and media are permitted for intended use.

**Scope**
- Inventory proposed text, audio, vocabulary and corpus sources.
- Record provenance, license/terms, attribution, restrictions and intended use.
- Define approval and replacement process for content with uncertain rights.
- Define checks that prevent unapproved assets from entering a release.

**Out of scope:** Legal advice or assuming public availability means reuse is permitted.

**Dependencies / gates:** G-05 and G-07 where learner data or third-party processing is implicated; hard prerequisite for source-dependent publication.

**Permitted paths:** Research/source register and content provenance tooling/docs.

**Acceptance**
- Every included source has recorded provenance and a reviewed permission basis.
- Unclear rights are marked blocked, not assumed permitted.
- Attribution obligations are retained in release metadata where required.
- A reviewer can trace a runtime asset to its source.

**Verification:** Audit a sample of every source category and confirm blocked assets fail release validation.

**Failure / block:** Unknown license/terms, missing attribution or unresolved restrictions.

### V0-016 — Create and approve instructional and unseen reading material

**Outcome:** A small reviewed reading-content set for both language directions, separating teaching input from transfer assessment.

**Scope**
- Create A1–A2-appropriate instructional reading and separate unseen assessment texts for en-US→pt-BR and pt-BR→en-US.
- Define learning objectives, target variety, difficulty rationale, comprehension constructs and scoring.
- Include provenance and release metadata.
- Obtain linguistic and pedagogical review; assessment items also require assessment-validity review.

**Out of scope:** Claiming comprehensive reading proficiency measurement or using the same memorized text as both instruction and unseen assessment.

**Dependencies / gates:** Hard: V0-005, V0-007, V0-015; G-05 and G-06. G-12 varieties must be resolved sufficiently for the content.

**Permitted paths:** Approved content source directories and review records only.

**Acceptance**
- Both directions are represented.
- Instructional and unseen assessment materials are distinguishable.
- Each assessment states construct, task demand, scoring and confounds.
- Accepted answers and distractors are reviewed.
- Provenance and approvals are attached to the exact content version.

**Verification:** Validate/build the release; run linguistic and pedagogical review checklist; independently inspect unseen-material separation.

**Failure / block:** No qualified reviewer, unlicensed source or no defensible assessment interpretation.

### V0-017 — Create and approve instructional and unseen listening material

**Outcome:** A small reviewed listening set for both directions with explicit audio variety and assessment conditions.

**Scope**
- Create instructional and unseen listening material for both language directions, using TTS-generated audio initially as approved by LLP-DEC-006.
- Record TTS engine/voice metadata where available, target variety, generation/version metadata, transcript policy and audio asset version.
- Keep the content/media contract capable of accepting reviewed human-sourced recordings in a future scope without making them a V0 dependency.
- Define comprehension construct, task demand, scoring and relevant confounds.
- Ensure audio is accessible through approved alternatives where required.

**Out of scope:** ASR, automated pronunciation scoring, learner recording or claims of broad accent coverage.

**Dependencies / gates:** Hard: V0-005, V0-007, V0-015; G-05, G-06 and G-08. OQ-012 target audio varieties must be resolved for included assets.

**Permitted paths:** Approved audio/content assets, metadata and review records only.

**Acceptance**
- Both directions have instructional and unseen assessment material.
- Audio assets have permission/provenance and version identity.
- Assessment conditions are documented (e.g. playback policy and transcript availability).
- Linguistic, pedagogical, assessment and accessibility checks are recorded.
- No unsupported speech or accent claims are made.

**Verification:** Release validation, playback integrity checks and human review of audio/transcript alignment.

**Failure / block:** Unclear rights, unreviewed target variety or no accessibility path.

### V0-018 — Implement audio asset and playback compatibility

**Outcome:** Reliable playback of approved TTS-first audio assets within the selected platform and explicitly approved offline constraints.

**Scope**
- Implement audio loading, playback state, failure handling and caching for approved TTS-generated assets according to the approved architecture.
- Support pre-generated/versioned audio assets; runtime synthesis is not assumed.
- Preserve metadata for language variety, voice characteristics, asset provenance, licensing and content version.
- Preserve asset and content-release version identity.
- Support the accessibility requirements and offline availability agreed for V0.
- Provide a stable abstraction to learning activities.

**Out of scope:** ASR, automated pronunciation scoring, learner recording, speech analytics and unapproved third-party speech services. TTS-first V0 audio is approved by LLP-DEC-006; provider and delivery details remain open.

**Dependencies / gates:** Hard: V0-002A, V0-006, V0-007 and approved audio assets from V0-017; G-02, G-08, G-11 and G-12 as applicable.

**Permitted paths:** Media adapter, approved asset pipeline and relevant tests.

**Acceptance**
- Supported audio assets play reliably on the approved target platform.
- Offline behavior matches the selected scope.
- Missing/corrupt assets fail clearly without corrupting learner evidence.
- Playback controls meet approved accessibility requirements.
- TTS-generated assets follow content approval and provenance gates.
- No unapproved recording, ASR or speech processing is present.

**Verification:** Online/offline playback, interrupted download, corrupt asset, update compatibility and keyboard/screen-reader checks.

**Failure / block:** Platform or hosting scope unapproved; audio behavior silently blocks core study.

### V0-019 — Define productive assessment rubrics and scoring

**Outcome:** Reviewed rubrics and scoring procedures for any writing/speaking capability claimed in V0.

**Scope**
- Define task-specific constructs, criteria, scale descriptors and scoring guidance.
- Separate writing and speaking criteria where their constructs differ.
- Define accepted evidence, reviewer qualifications, feedback and disagreement handling.
- Specify limitations and whether productive assessment is included in the initial release.

**Out of scope:** Automated scoring or AI evaluation without separate validation and approval.

**Dependencies / gates:** Hard: V0-003B, V0-005, V0-011; G-03, G-04, G-05 and G-06. G-11 if recording or speech technology is proposed.

**Permitted paths:** Rubric and assessment specification documents/content only until approval.

**Acceptance**
- Each rubric measures explicit constructs with observable descriptors.
- Scoring examples and borderline cases are reviewed.
- Reviewer qualifications and workflow are documented.
- Reliability limitations are explicit; no inter-rater reliability claim without data.
- If reviewer capacity is unavailable, the corresponding productive capability is explicitly excluded or deferred.

**Verification:** Independent scoring exercise on sample responses; document disagreement and rubric revision.

**Failure / block:** Vague holistic scores, no reviewer availability or automated scoring assumed by default.

### V0-020 — Separate UI, native and target-language content

**Outcome:** An approved language-context model that prevents accidental mixing of interface, learner-native and target-language text.

**Scope**
- Define distinct language roles in content and runtime context.
- Specify fallback behavior when a translation is unavailable.
- Ensure target-language examples and audio are not silently substituted with UI-language content.
- Define direction-aware content rendering.

**Out of scope:** Choosing the product's interface language or visual UX.

**Dependencies / gates:** Hard: V0-002A, V0-006 and V0-007; G-02 and G-08. Soft: V0-010.

**Permitted paths:** Language-context contract, content metadata and rendering logic approved by V0-006.

**Acceptance**
- UI language, learner/native language and target language are separate fields/concepts.
- Both approved learning directions are supported.
- Missing translations have explicit fallback behavior.
- Content metadata is validated.
- No interface language is selected without Lucas's approval.

**Verification:** Test both directions, missing translation, mixed-language examples and fallback cases.

**Failure / block:** Language roles inferred from a single locale setting or UX language assumed.

### V0-021 — Implement accessibility requirements for learning activities

**Outcome:** Accessible activity behavior against an explicitly approved standard and test plan.

**Scope**
- Translate approved accessibility requirements into reusable activity-level patterns.
- Cover keyboard operation, focus order, semantics, contrast, text scaling, captions/transcripts and non-audio alternatives as applicable.
- Define manual and automated verification coverage.
- Record exceptions and remediation.

**Out of scope:** Selecting the applicable standard or making broad UX redesign decisions without Lucas.

**Dependencies / gates:** G-08; hard: V0-002A and V0-006. Soft: V0-016–020.

**Permitted paths:** Shared accessibility primitives, activity UI and tests explicitly approved by the UX/architecture decision.

**Acceptance**
- Target standard and conformance scope are named.
- Core activity flows are keyboard operable.
- Assistive technology receives meaningful labels, roles and status updates.
- Audio-dependent content has approved accessible alternatives.
- Known exceptions are documented and do not silently pass.

**Verification:** Run approved automated accessibility checks plus documented manual keyboard and screen-reader checks. Automated checks alone are insufficient.

**Failure / block:** No approved standard, inaccessible core learning flow or unreviewed interaction changes.

### V0-022 — Implement productive submission and human-review lifecycle

**Outcome:** A traceable workflow for learner writing/speaking submissions and human review, if productive assessment is included.

**Scope**
- Implement submission identity and immutable submitted version.
- Track submission, queue, review, accepted/rejected evidence and correction/supersession states.
- Bind each review to exact task, content, rubric and submission versions.
- Record reviewer identity, timestamp, criterion-level ratings and feedback.
- Apply privacy, consent, retention and access rules.

**Out of scope:** Automated AI scoring, public sharing, unapproved recording or indefinite retention.

**Dependencies / gates:** Hard: V0-003B/D, V0-005, V0-019; G-03, G-05, G-06, G-07 and G-11 as applicable.

**Permitted paths:** Productive assessment domain/service, approved storage and reviewer UI paths only after architecture and UX approval.

**Acceptance**
- A reviewer evaluates the exact submitted version.
- Rubric and reviewer provenance are retained.
- Accepted evidence is created only through the approved review process.
- Rejected or revised work does not erase earlier history.
- Consent, visibility, retention and deletion behavior are implemented before real learner data is collected.
- If qualified reviewer operations are unavailable, productive assessment is not represented as supported.

**Verification:** End-to-end lifecycle tests, access-control tests, version mutation tests, deletion/retention tests and audit-trail checks.

**Failure / block:** No privacy approval, reviewer capacity, approved rubric or immutable submission reference.

### V0-023 — Present assessment coverage and evidence limitations in learner UI

**Outcome:** An owner-approved interface that accurately communicates what has and has not been assessed.

**Scope**
- Show assessed, partially assessed and not-assessed capability states.
- Explain the evidence basis and limitations of any estimate.
- Distinguish observed performance, estimate and uncertainty.
- Explain review scheduling rationale only to the extent supported by the approved policy.
- Avoid CEFR labels unless G-10 is approved.

**Out of scope:** Choosing visual design, dashboard structure, terminology or interface language without Lucas.

**Dependencies / gates:** Hard: V0-009, V0-011, V0-012 and approved UX direction; G-03, G-04, G-08 and G-09. G-10 for CEFR.

**Permitted paths:** UI components and UX documentation explicitly approved by Lucas; domain calculation changes are out of scope.

**Acceptance**
- UI does not imply all nine dimensions are assessed.
- Insufficient evidence is not shown as low proficiency.
- Estimates link to their evidence basis and disclose limitations.
- Uncertainty labels do not imply unvalidated probability.
- Copy and layout are owner-approved and accessible.

**Verification:** UX review against synthetic profiles: no evidence, partial coverage, conflicting evidence, strong evidence and unassessed dimensions; accessibility checks.

**Failure / block:** Misleading proficiency claims, unapproved UX or unsupported CEFR presentation.

### V0-024 — Verify release integrity, historical evidence and review consistency

**Outcome:** A release-level verification suite proving that content changes and policy updates do not corrupt historical learner records.

**Scope**
- Test content-release validation and compatibility.
- Test historical attempts against original content/assessment/rubric versions.
- Test rebuild of derived state from source evidence.
- Test correction/invalidation history and review consistency.
- Verify language configuration compatibility.

**Out of scope:** CI automation unless separately approved; efficacy studies.

**Dependencies / gates:** Hard: V0-003B–D, V0-004, V0-007–012 and V0-019/022 where included; G-03 and G-06.

**Permitted paths:** Test suites, fixtures and release-validation tooling approved by V0-006.

**Acceptance**
- Invalid releases are rejected.
- Historical records remain interpretable after content updates.
- Derived state can be rebuilt with recorded policy versions.
- Corrections preserve audit history.
- Contract tests cover both directions and configured capabilities.
- Verification report distinguishes automated checks from human review.

**Verification:** Run exact approved test commands against old/new release fixtures and export a machine-readable or human-readable verification report.

**Failure / block:** Historical reinterpretation, missing provenance or only happy-path testing.

### V0-025 — Implement PWA offline behavior and safe update compatibility

**Outcome:** The approved PWA scope supports reliable offline study and safe application/content updates.

**Scope**
- Implement installation and caching for the approved platform.
- Support the offline capabilities selected in V0-001.
- Define update activation and active-session behavior.
- Handle app/content/data compatibility and interrupted updates.
- Preserve learner evidence across restarts and updates.

**Out of scope:** Selecting a provider without approval, automatic deployment or implementing synchronization outside the approved contracts. Multi-device synchronization direction is approved by LLP-DEC-003.

**Dependencies / gates:** Hard: V0-001, V0-002A, V0-003A/D, V0-006, V0-008, V0-007 and approved sync/privacy contracts; G-01, G-02, G-07, G-12.

**Permitted paths:** PWA/service-worker/build configuration and offline tests approved by V0-006. CI/workflow paths remain forbidden without G-13.

**Acceptance**
- Installed app starts and supports the approved offline learning flows.
- Evidence persists across reload/restart.
- Updates do not unexpectedly change an active session's activity/scoring version.
- Interrupted updates recover safely.
- Incompatible data is not silently discarded.
- Limitations are visible and documented.

**Verification:** Fresh install, offline reload, active session during update, interrupted update, storage exhaustion and recovery scenarios.

**Failure / block:** Data loss, stale content interpreted as current, or offline claims beyond tested behavior.

### V0-026 — Define pilot privacy, consent and operational safeguards

**Outcome:** A documented pilot-readiness decision and safeguards; no pilot is authorized by this ticket alone.

**Scope**
- Define eligible participants consistent with LLP-DEC-002 (adults 18+).
- Define data minimization, purpose, retention, deletion, access and export.
- Define consent, support, incident handling and contact process.
- Assess whether recordings or sensitive learner submissions are collected.
- Define accessibility accommodations and operational responsibilities.

**Out of scope:** Legal advice, launching a pilot, collecting real data or changing the adult-only scope.

**Dependencies / gates:** G-07 and G-08; hard: V0-001 and V0-002A. Soft: V0-018, V0-022, V0-025 and V0-029.

**Permitted paths:** Privacy/operations documentation and approved configuration paths only.

**Acceptance**
- Legal review is obtained where required.
- Data inventory and retention/deletion schedule are explicit.
- Consent and withdrawal behavior are documented.
- No data is collected before required approval.
- Incident and support ownership are named.
- Pilot remains blocked until Lucas separately authorizes it.

**Verification:** Review data-flow inventory against implemented collection points; test deletion/export in a non-production environment.

**Failure / block:** Unresolved legal/privacy questions, unclear operational ownership or pilot activity without approval.

### V0-027 — Conduct controlled usability and learning-workflow pilot

**Outcome:** A bounded evaluation of usability and workflow feasibility, with no unsupported efficacy claim.

**Scope**
- Execute an owner-approved protocol with eligible adult participants.
- Evaluate onboarding, task comprehension, accessibility barriers, offline workflows and reviewer operations.
- Record protocol deviations, limitations and adverse events.
- Separate usability findings from learning-outcome evidence.

**Out of scope:** Claiming improved proficiency from a small usability pilot; recruiting minors; changing product scope without approval.

**Dependencies / gates:** Hard: V0-026 and stable pilot build; G-05, G-07, G-08 and G-14 as applicable. G-14 is required for any effectiveness study or efficacy claim.

**Permitted paths:** Approved research protocol, anonymized findings and pilot operations documentation. Participant data must remain in approved systems and locations.

**Acceptance**
- Lucas approves protocol, eligibility, recruitment, consent and stop criteria.
- Required reviewers and support are available.
- Findings distinguish usability, feasibility and learning outcomes.
- Limitations and sample characteristics are disclosed without overgeneralization.
- No public efficacy claim is made without appropriate study design and evidence.

**Verification:** Protocol checklist, consent audit, data-handling audit and findings review.

**Failure / block:** Missing consent/privacy approval, inadequate safeguarding, or findings presented as proof of effectiveness.

### V0-028 — Maintain canonical architecture, pedagogy, product and operations documentation

**Outcome:** Documentation remains consistent with approved implementation and decisions.

**Scope**
- Update canonical documents when approved behavior changes.
- Keep decision records, open questions, requirements, architecture contracts and operations guidance linked.
- Remove contradictions only within the approved task scope.
- Record verification status and known limitations.

**Out of scope:** Broad rewrites, silently changing approved decisions or duplicating canonical material.

**Dependencies / gates:** Soft dependency on all implementation tickets; any decision change requires the relevant approval gate.

**Permitted paths:** Only canonical documentation paths relevant to the approved implementation ticket.

**Acceptance**
- Each fact has one canonical home.
- Approved decisions are recorded in `docs/decisions/`.
- Unresolved issues remain in open questions.
- Documentation matches shipped behavior and does not overstate verification.
- No unrelated content is deleted or rewritten.

**Verification:** Link/path checks where available; manual consistency review against changed code and decision records.

**Failure / block:** Documentation silently changes scope, decision status or product claims.

### V0-029 — Establish hosted PWA deployment, production verification and rollback

**Outcome:** A manually deployable hosted PWA and backend/API synchronization service with verified production-origin behavior, recovery and rollback.

**Scope**
- Select and approve hosting provider, operational owner and cost constraints.
- Configure HTTPS, production build/release identity and backend/API service deployment.
- Define manual client and backend deployment, compatibility and rollback procedures.
- Verify installability, offline reload, content delivery, synchronization, authentication integration and data compatibility from the hosted origin.
- Document backend backup, recovery, monitoring and operational ownership.

**Out of scope:** Automatic deployment, CI/CD, choosing a provider without approval, or production learner-data collection.

**Dependencies / gates:** Hard: V0-002A, V0-025 and hosting/platform decision; G-02, G-12 and G-13 if automation is proposed. G-07 before handling learner data.

**Permitted paths:** Hosting/deployment configuration and operations documentation explicitly approved by Lucas. Workflow/CI files are forbidden unless separately authorized.

**Acceptance**
- Hosting provider and operational owner are approved.
- Client and backend releases are versioned, compatible and served through approved secure endpoints.
- Installation, offline learning and later synchronization are verified from the actual hosted origin.
- Backend backup/recovery and client/server rollback to compatible releases are documented and tested.
- Deployment is manual unless automatic deployment receives separate approval.
- No learner data is collected before privacy gates pass.

**Verification:** Manual release to a non-production or approved test environment; production-origin install/offline/update/rollback checklist; exact outputs recorded.

**Failure / block:** Provider/owner not selected, unverified production-origin behavior, no rollback, or unauthorized CI/deployment automation.

## 5. Dependency and sequencing plan

This is a proposed dependency order, not a schedule or authorization. Work can be parallelized only where its hard dependencies and approval gates are met.

| Stage | Tickets | Exit condition |
|---|---|---|
| A. Owner decisions | V0-001, V0-002A | D-01 recorded; D-02 evaluation approach recorded; stack selected in LLP-DEC-011; PowerSync acceptance gate remains pending |
| B. Domain contracts and architecture boundaries | V0-003A–D, independent consistency review, V0-002B | Four domain/evidence/content contracts reviewed and approved; consistency review complete; Lucas approves V0-002B boundaries. V0-004 remains a separate hard prerequisite for evidence-estimate implementation |
| C. Governance and boundaries | V0-005, V0-006, V0-015 | Review roles, package boundaries and source-permission process established |
| D. Content pipeline | V0-007 | Representative samples validate and release process is approved |
| E. Core persistence and services | V0-008, V0-009, V0-010, V0-011A, V0-011 | Source data, derived state, language services and applicability are implemented and tested |
| F. Learning engine | V0-012, V0-013, V0-014 | Estimates, scheduler and cross-language contracts pass acceptance |
| G. Curriculum and media | V0-016, V0-017, V0-018 | Both directions have reviewed reading/listening samples and reliable playback |
| H. Productive assessment (conditional) | V0-019, V0-022 | Rubrics and human-review operation approved and available; otherwise excluded |
| I. Learner experience | V0-020, V0-021, V0-023 | Language separation, accessibility and evidence-limitation UX approved by Lucas |
| J. Release and operations | V0-024, V0-025, V0-026, V0-028, V0-029 | Integrity, offline, privacy, documentation and hosted release gates pass |
| K. Pilot (separate authorization) | V0-027 | Lucas approves pilot protocol and start |

### 5.1 Key dependency edges

- V0-001 → V0-003A/D, V0-008, V0-025 and V0-029; detailed identity/sync/privacy contracts are hard prerequisites for sync implementation.
- V0-002A → V0-002B and all technology-dependent evaluation/contract work.
- V0-002B → V0-006 and implementation tickets that require approved package boundaries.
- V0-003A/B → V0-003C and V0-004; V0-003D → V0-007 and V0-025.
- V0-005 → V0-007, V0-016/017 and V0-019/022.
- V0-006 → all implementation tickets that need package or runtime boundaries.
- V0-007 → V0-016/017 and V0-024/025.
- V0-008 + V0-009 + V0-010 + V0-011 → V0-012.
- V0-009 + approved scheduler policy → V0-013.
- V0-010 → V0-014; V0-011/012 also feed its contract coverage.
- V0-019 + V0-005 + privacy approval → V0-022.
- V0-009 + V0-011 + V0-012 + UX approval → V0-023.
- V0-008 + V0-007 → V0-024/025.
- V0-025 + approved client/backend hosting and operations → V0-029.
- V0-026 + stable release + explicit pilot approval → V0-027.

### 5.2 Parallel work that may be possible

- Linguistic research and curriculum design may proceed in parallel with technology-neutral domain contract review.
- Source/license inventory may proceed while content pipeline requirements are defined.
- Reviewer availability can be confirmed before authoring milestones.
- Accessibility requirements research can proceed before UX implementation, but final interaction design requires owner approval.
- Hosting-provider comparison can proceed as discovery, but no provider is selected until Lucas approves.

## 6. Cross-ticket Definition of Done

An implementation ticket is complete only when all applicable items pass:

### Domain and data integrity
- Source evidence is preserved and traceable.
- Derived state is reproducible or its non-reproducible aspects are explicitly justified and approved.
- Historical attempts retain the versions and conditions under which they occurred.
- Invalid, duplicate, conflicting and incomplete data have defined behavior.
- No silent data loss or reinterpretation occurs.

### Pedagogical and linguistic validity
- Every supported activity has a learning objective.
- Every assessment identifies the construct and mode it measures.
- Instructional input is distinguished from unseen assessment material where transfer is claimed.
- Answer keys, examples, audio and scoring have the required review status.
- Unassessed dimensions are labelled as such.
- Language-specific behavior has qualified review; tests alone do not establish linguistic correctness.

### Engineering quality
- Domain logic respects approved boundaries.
- Runtime inputs and persisted data are validated.
- Unit, integration and contract tests cover relevant behavior.
- Both supported language directions remain functional.
- Exact commands, environment, outputs and exit codes are recorded.
- No CI or automated sweep runs without explicit authorization.

### Product, privacy and accessibility
- Learner-facing claims match available evidence.
- UX decisions have Lucas's approval.
- Accessibility checks meet the approved scope.
- Privacy and consent requirements are satisfied before personal data collection.
- Export, deletion, retention and recovery behavior match approved policy.

### Approval
- Required decision gates are recorded as approved.
- All acceptance criteria are marked verified, partly verified or unverified with evidence.
- Lucas approves the deliverable before the next owner-gated batch begins.
- Completion of one ticket does not automatically authorize dependent tickets.

## 7. Explicit exclusions and unresolved items

The following remain open or deferred and must not be smuggled into ticket implementation:

- OQ-001 licensing choice for the repository.
- OQ-002 stack selection is resolved by LLP-DEC-011 and amended by DEC-018/022/035; PowerSync acceptance is closed for the beta.
- OQ-004 target platforms beyond the V0 scope and technology/platform selection approved for the demo/V0; no platform beyond the approved scope is implied.
- OQ-005 CEFR mapping and certification.
- OQ-006b learner-model implementation details not covered by approved contracts.
- OQ-007 scheduler algorithm and validation beyond the approved experimental V0 policy.
- OQ-008 content authors/reviewers and capacity.
- OQ-009 content/data sources and licenses.
- OQ-010 optional AI feature/provider choices; core learning runtime independence is approved by LLP-DEC-005.
- OQ-011 linguistic research and qualified validation.
- OQ-012 exact language varieties, regional coverage and audio accents.
- OQ-013 detailed synchronization, identity, conflict, retry, idempotency, recovery and migration behavior.
- OQ-014 privacy, legal, retention, deletion, consent and portability details.
- OQ-015 TTS provider, voice, asset-generation/delivery and offline behavior; ASR and learner recording are not approved.
- OQ-016 accounts and business model.
- OQ-017 effectiveness evaluation.
- OQ-018 accessibility standard and interface language.
- OQ-019 repository governance and CI.
- Hosting provider, operational owner, pilot protocol and reviewer capacity.

LLP-DEC-001 through LLP-DEC-009 are approved decision records and constraints, not open decisions. The approved conceptual learner model must not be silently replaced by an implementation proposal.

## 8. Approval request and next steps

Lucas is asked to review this document as a ticket-specification proposal, not as a request to approve every architecture decision.

Suggested review sequence:

1. Confirm that ticket outcomes and boundaries cover the intended V0 scope.
2. Correct any ticket that misstates an existing requirement or approved decision.
3. Review the selected foundation and mandatory PowerSync acceptance gate; approve the V0-003A–D contracts and V0-002B boundaries separately. OQ-013/OQ-014/OQ-016 and hosting remain owner gates.
4. Approve only a bounded implementation batch whose prerequisites are satisfied.
5. Keep blocked tickets visible rather than weakening their acceptance criteria to make them appear ready.

**Research dependency:** LLP-ARCH-007 is already documented in [the Brazilian Portuguese and American English research review](../research/brazilian-portuguese-american-english-review.md). Its conclusions are design inputs, not an approved syllabus or substitute for qualified linguistic review; reconcile applicable findings with language-specific requirements before language-dependent implementation.

## 9. Change and verification record

- This existing ticket-specification proposal was reconciled with the approved decisions D-01–D-07 and the current architecture/roadmap records.
- D-01–D-07 remain unchanged; detailed technical designs and the V0-002B/V0-011A approval gates remain open.
- No application code, CI workflow, deployment or pilot is authorized.
- No local checkout is modified.
- Verify the complete documentation diff against the pre-task branch head and confirm that only the files and issues authorized by LLP-DOC-ARCH-009 changed.


## 10. Architecture contract and decision status update (22/12/2026)

- OQ-002 is resolved by Lucas's approval in [LLP-DEC-011](../decisions/technology-foundation.md). The selected stack is not implementation authorization.
- V0-003A–D contract proposals are documented in [V0-003A](v0-003a-domain-entities-and-identifiers.md), [V0-003B](v0-003b-assessment-attempt-evidence-contract.md), [V0-003C](v0-003c-proficiency-estimate-and-aggregation-contract.md) and [V0-003D](v0-003d-content-versioning-and-release-contract.md).
- Their independent consistency review is [LLP-ARCH-012](v0-003-contract-consistency-review.md): PASS WITH CONDITIONS; no internal blocker found. V0-003A–D and V0-002B were subsequently approved under LLP-DEC-012; S-01–S-04 remain hard dependencies.
- [V0-002B](v0-002b-architecture-and-package-boundaries.md) is the approved architecture/package-boundary baseline. V0-006 design is unlocked; workspace and application implementation are not authorized.
- The bounded PowerSync evaluation in LLP-DEC-013 is historical and closed for this beta by DEC-018/022/035. Do not run remaining PowerSync evaluation tasks for this beta.
- OQ-013, OQ-014, OQ-016, hosting, OQ-018 and other owner gates remain open as identified in the decision and architecture records.
- No application code, workspace, cloud resource, CI, deployment, PR or merge is authorized.


## 11. Owner approval and next-task status (22/12/2026)

- LLP-DEC-012 records Lucas's approval of V0-003A–D and V0-002B. LLP-ARCH-012's S-01–S-04 remain hard dependencies; approval does not waive them.
- V0-006 design is approved under LLP-DEC-014 and selects npm workspaces. No workspace or application files, manifests, lockfiles or dependencies are authorized.
- LLP-DEC-013 authorizes the bounded PowerSync evaluation. Its plan is [powersync-acceptance-evaluation-plan](powersync-acceptance-evaluation-plan.md). Local installs, services, databases and browser automation require separate Lucas-approved runner tasks.
- V0-007 remains blocked on V0-005, approved content-governance roles/workflow, source rights and OQ-008/OQ-009/OQ-011. V0-004 and V0-011A remain hard prerequisites for evidence/estimate implementation under S-02.
- OQ-013, OQ-014, OQ-016 and hosting remain Lucas's gates; UX remains owner-approved.


## 12. Follow-on architecture status (22/12/2026)

- [V0-004](v0-004-evidence-quality-independence-and-correction-contract.md) is the approved evidence validity/quality/independence/correction contract under LLP-DEC-014; implementation remains separately gated.
- [V0-011A](v0-011a-dimension-assessment-applicability-contract.md) is the approved applicability contract under LLP-DEC-014. Writing, speaking, fluency and pronunciation production are not currently supportable; this is not a permanent exclusion. V0-011 implementation and learner-facing capability claims remain gated.
- [V0-005](v0-005-content-quality-and-approval-workflow.md) is an approved governance baseline, not yet operational. Reviewer qualifications/availability, rights clearance and release authority remain open; V0-007 content release remains blocked.
- [LLP-ARCH-019](v0-004-v0-011a-v0-005-architecture-review.md) returned PASS WITH CONDITIONS. Its S-01–S-03 findings are retained as hard dependencies.


## 13. Current decision reconciliation and ticket-gate overlay (31/12/2026)

**This section is authoritative over conflicting earlier gate/status statements in Sections 1–12.** The original ticket specifications remain a historical baseline; all ticket implementation still requires a separate bounded Lucas approval.

### 13.1 Superseded gates and corrections

| Earlier ticket/gate assumption | Current ruling |
|---|---|
| G-02: PowerSync acceptance is a mandatory pre-implementation gate | **Superseded for the beta.** PowerSync is archived/historical. The active server path is application-owned Fastify + PostgreSQL. DEC-035 defines PostgreSQL-only local Compose. |
| G-12: hosting provider/topology entirely undecided | **Topology approved, provider open.** One small paid VPS when external testers join; Fastify serves PWA and connects to PostgreSQL on the same origin. Manual deployment; no CI. |
| G-08: accessibility and interface language unresolved | **Resolved by DEC-026:** pt-BR UI, English content, on-demand Portuguese help, WCAG 2.2 AA. Implementation and verification remain gated. |
| G-13: CI introduction undecided | **CI deferred by DEC-035.** Detailed branch/review/merge governance remains open; no CI or Actions run is authorized. |
| G-01: detailed sync design wholly open | Local-first remains approved; the application-owned server protocol has passed the supplied source-level review. PWA integration/browser acceptance remains pending. |
| G-11: TTS provider and delivery wholly open | Pre-generated audio approved; Azure Neural TTS provisional pending the listening test (DEC-030). |
| OQ-007 scheduler wholly open | Fixed 1/3/7/14/30-day schedule approved; failure/reset behavior remains open (DEC-032). |

### 13.2 Current ticket-level constraints

- **V0-001 / V0-008 / V0-009 / V0-025 / V0-029:** use the application-owned sync protocol and DEC-019 auth model. Refresh credential is HttpOnly cookie-only; the short-lived access token is page-memory Bearer. Never describe the whole API as cookie-authenticated.
- **V0-002A / V0-002B / V0-006:** use the selected React/TypeScript/Vite PWA, Node 26/Fastify and PostgreSQL 18.x foundation; npm workspaces with `sync-protocol` and `sync-client`. Do not revive PowerSync as the beta sync dependency.
- **V0-005 / V0-007 / V0-015–V0-018 / V0-024:** normal content releases require independent qualified review and rights clearance. A1-01 is experimental and not approved for normal release.
- **V0-008 / V0-026 / V0-027 / V0-029:** OQ-014 remains a hard gate before real learner data. Approved pilot design is not pilot-start authorization.
- **V0-011 / V0-012 / V0-019 / V0-022 / V0-023:** follow DEC-027/034. Written production receives manual feedback; rubric dimension names remain open. Limited/Moderate/Strong are dimension-level proficiency states; do not add numeric grades, automated rubric scores or overall learner-facing CEFR proficiency claims.
- **V0-013:** implement the approved fixed 1/3/7/14/30-day schedule only within its approved scope; failure/reset behavior remains open.
- **V0-017 / V0-018:** pre-generated audio is the approved direction; Azure Neural TTS is provisional pending the listening test.
- **V0-020 / V0-021 / V0-023:** interface and accessibility baseline is pt-BR UI, English learning content, on-demand Portuguese help, WCAG 2.2 AA.
- **V0-025:** one explicitly downloaded lesson fully usable offline; updates only after learner confirmation; Chrome Windows/Android and Safari iOS supported, Firefox best-effort.
- **V0-028:** keep these ticket specifications and linked docs synchronized with canonical DEC-019–035; do not let historical proposal text override later decisions.
- **V0-029:** one small paid VPS when external testers join; manual deployment, no CI. Provider, budget and deployment/rollback runbook remain open.

### 13.3 P1 PWA acceptance requirements

The following must be explicit acceptance criteria in the PWA implementation ticket before that ticket can be accepted:

1. Real-browser two-tab refresh test; both tabs remain usable without unintended refresh-family revocation.
2. Browser bootstrap passes `navigator.locks` to the storage/sync coordination layer and tests verify actual use.
3. Without Web Locks, enforce a one-active-app-tab policy. BroadcastChannel may detect/notify but is not the correctness primitive; a second tab must be blocked from writes and sync.
4. Cross-tab storage correctness test.
5. Downloaded lesson works after network loss and reload.
6. Update confirmation and compatibility checks preserve pending/rejected outbox work.
7. Service worker never caches authentication responses.

Quota, eviction and private-browsing limitations must be documented. `navigator.storage.persist()` is best-effort and must not be represented as a durability guarantee.

### 13.4 Current verification status

The server source-level review passed on the supplied excerpts. Claude reports 336/336 tests passing against throwaway PostgreSQL 18.7; this was not independently reproduced here. The source remains uncommitted and this ticket-specification document does not authorize its commit.

Client engine snapshot tests and reported fixes are documented in the review handoff, but real-browser PWA bootstrap, two-tab refresh and cross-tab storage acceptance remain pending. No PWA implementation is accepted merely because the server review passed.

No ticket inclusion, decision approval or source-review PASS authorizes application implementation, commit, deployment, CI, pilot activity or real learner-data use.