# Open Questions

Status: Canonical register of undecided items, reclassified after Architectural Review 01. Owner of decisions: architect (ChatGPT) with Lucas as final authority. When a question is decided, record the decision in a new file in this folder and mark the question resolved here; do not delete it.

**Approved decisions are recorded in LLP-DEC-001 through LLP-DEC-014.** Remaining entries below are unresolved questions; proposals are not approved unless a linked decision record says so.

Classes: **A** Immediate foundational decisions · **B** Detailed architecture decisions · **C** Deferred.

## Proposed decisions from Architectural Review 01

Status: proposed by the architect, not approved by Lucas. Recorded in the documents linked.

| ID | Proposed decision | Where |
|---|---|---|
| PD-01 | Use evidence levels E1–E4; CEFR is an external framework, not an evidence level; classify learning principles separately from software implementations | [research-overview](../research/research-overview.md) |
| PD-02 | Keep the nine dimensions in three groups (linguistic knowledge, language skills, performance and communicative competence) | [proficiency-framework](../pedagogy/proficiency-framework.md) |
| PD-03 | Recognition, recall and application are assessment modes, not sequential states; perception and production are distinguishable; estimates keep knowledge, performance and confidence distinct | [proficiency-framework](../pedagogy/proficiency-framework.md#requirements-on-the-proficiency-model) |
| PD-04 | Adopt the roadmap Phases 0–5; privacy, accessibility, offline and sync are cross-cutting | [roadmap](../product/roadmap.md) |
| PD-05 | Adopt the architectural requirements: difficulty ≠ proficiency; content provenance, versioning and validation; assessment validity; no automatic trust of AI content; data portability; insufficient evidence ≠ poor performance; translation is a tool; pedagogy over gamification; no LLM dependence for core learning | [curriculum-design](../pedagogy/curriculum-design.md#content-requirements), [architecture-overview](../architecture/architecture-overview.md), [ai-integration-principles](../architecture/ai-integration-principles.md) |

Review 01 supplied the classification below and the proposals above. It supplied no per-question recommendations, so none are recorded for individual questions.

## Approved V0 scope decisions

The V0 plan revision records approved decisions D-01–D-07 in [LLP-DEC-003–009](.). These settle synchronization direction, the demo/V0 technology-evaluation approach, core runtime-AI independence, TTS-first audio, roadmap scope, evidence transparency and separate content approval gates. They do not authorize implementation or settle detailed technical contracts.

V0-003A–D and V0-002B were approved under LLP-DEC-012. The bounded PowerSync acceptance evaluation was authorized under LLP-DEC-013; local execution still requires a separate approved runner task. Lucas approved V0-004 and V0-011A, V0-005 as a governance baseline, npm workspaces for V0-006, and the PowerSync browser matrix as an evaluation target under LLP-DEC-014. The two local PowerSync execution tasks remain unapproved. Remaining owner gates include OQ-013, OQ-014, OQ-016 and hosting.

## A. Immediate foundational decisions

### OQ-002
**RESOLVED — Demo/V0 technology foundation selected.** Lucas approved the stack recorded in [LLP-DEC-011](technology-foundation.md): React + TypeScript + Vite PWA; PowerSync Web with persistent OPFS-backed SQLite; Node.js 26 LTS + TypeScript + Fastify modular monolith; PostgreSQL 18.x; Vitest and Playwright. The PWA is intended for desktop and phone browsers, installed or not. The PowerSync acceptance evaluation is a mandatory pre-implementation gate: synthetic data only, isolated non-production environment, no cloud resources and no CI. Passing the evaluation does not itself authorize implementation. OQ-013 and OQ-014 remain open for detailed synchronization and privacy/legal requirements. Hosting, operational ownership and account/identity provider choices remain open.

### OQ-003
**RESOLVED — Initial learner profile.** The approved profile is recorded in [LLP-DEC-002](initial-learner-profile.md): adult learners aged 18 and older; both en-US to pt-BR and pt-BR to en-US; an initial A1–A2 curriculum; broad learning goals; and self-directed study with no minimum daily commitment or fixed schedule. Minors are outside the initial scope.

Offline support is a cross-cutting requirement; specific offline capabilities and synchronization behavior remain open under [OQ-013](#oq-013). Privacy and legal requirements remain open under [OQ-014](#oq-014). Accessibility must not exclude learners; applicable standards and interface-language requirements remain open under [OQ-018](#oq-018). Language varieties, content authoring, and content sources and licensing remain open under OQ-012, OQ-008 and OQ-009 respectively.

### OQ-004
**RESOLVED — Initial target platform.** The initial product target is a web-first, installable PWA; native app distribution is deferred until a concrete requirement justifies it. Recorded in [LLP-DEC-010](web-first-pwa.md). This selects the platform category only, not the framework, sync provider, hosting or identity provider.

### OQ-006
**RESOLVED — Conceptual learner model.** The approved conceptual model is recorded in [LLP-DEC-001](learner-model.md) and specified in [learner-model-concept](../pedagogy/learner-model-concept.md). The decision retains the nine existing dimensions as the initial organizing set, distinguishes cross-cutting constructs, subskills and learning items, and establishes evidence, assessment-mode, uncertainty, validity and freshness requirements. Detailed taxonomy and statistical treatment remain open for subsequent design and validation.

Implementation details remain deferred under [OQ-006b](#oq-006b).

### OQ-008
**Content authoring.** Who writes and reviews content, workflow, quality gates, and how provenance, versioning and validation status are maintained.

### OQ-009
**Content and data sources, and licensing.** Frequency lists, corpora, texts, audio, with licensing.

### OQ-011
**Research and linguistic validation.** A targeted narrative review is recorded in [brazilian-portuguese-american-english-review](../research/brazilian-portuguese-american-english-review.md), with additional sources in [references](../research/references.md). This is not a systematic review; some full texts/methods remain unaudited, evidence is asymmetric between directions, and qualified linguist/native-speaker educator review and reviewer availability are still required.

### OQ-012
**Language varieties.** Which pt-BR and en-US varieties are the standard targets for text, audio and pronunciation; regional coverage.

### OQ-013
**RESOLVED IN DIRECTION; DETAILS OPEN — Local-first with backend synchronization is approved by [LLP-DEC-003](local-first-synchronization.md).** Remaining: offline capability boundaries, stable identity semantics, device/server responsibilities, API and synchronization protocol, upload/download semantics, retries, idempotency, duplicate detection, conflict handling, convergence, recovery, migration and scheduling consistency. See [offline-first-requirements](../architecture/offline-first-requirements.md). PowerSync is selected conditionally by LLP-DEC-011; its acceptance gate and the application-owned authorization/domain conflict rules remain prerequisites.

### OQ-014
**Privacy principles.** Data collected, retention, third-party sharing, applicable laws, consent, access, deletion and portability. Needs legal input and must be resolved before synchronizing personal learner data.

### OQ-019
**Repository governance.** Branching and review process, whether and when CI is introduced, who approves merges.

## B. Detailed architecture decisions

### OQ-005
**CEFR mapping method.** How internal estimates map to reported CEFR levels and how the mapping is validated. See [proficiency-framework](../pedagogy/proficiency-framework.md#external-reference-cefr).

### OQ-006b
**Learner model implementation details.** Representation, update method and storage of evidence and confidence. Follows [OQ-006](#oq-006). The V0-003C contract defines conceptual semantics and derivation requirements, not a database schema or calibrated statistical model.

### OQ-007
**Review scheduling approach.** Which algorithm family, and how it is validated against learner data (an E4 hypothesis; see [learning-methods](../research/learning-methods.md#e4--product-hypotheses-requiring-validation)).

### OQ-010
**Optional AI usage and providers.** [LLP-DEC-005](runtime-ai-independence.md) approves independence of core learning from runtime LLM/cloud-AI services. Optional AI capabilities, providers, execution location, data flows, privacy controls and cost limits remain open. See [ai-integration-principles](../architecture/ai-integration-principles.md).

### OQ-015
**TTS implementation details and future speech scope.** [LLP-DEC-006](tts-first-audio-scope.md) approves TTS-first audio for V0; provider/engine, target voice/variety, pre-generated versus runtime synthesis, quality, offline behavior, caching and fallback remain open. ASR, automated pronunciation scoring and learner recording are not approved.

### OQ-017
**Evaluation of effectiveness.** How the product will be shown to improve proficiency (study design, external measures). See [assessment-and-evidence](../research/assessment-and-evidence.md).

### OQ-018
**Accessibility and interface language.** Accessibility standards to meet; UI language(s).

## C. Deferred decisions

### OQ-001
**License.** Which license applies? Not assumed; no LICENSE file exists. Owner: Lucas.

### OQ-016
**Accounts and business model.** Authentication, pricing, funding. Out of scope until decided.

## Reclassification from the first draft

Moved to A: OQ-008, OQ-009, OQ-012, OQ-013 (now "requirements"), OQ-014 (now "principles"), OQ-019. Moved to B: OQ-005, OQ-007, OQ-010, OQ-015, OQ-017, OQ-018. Moved to C: OQ-001, OQ-016. OQ-002 moved to A as an active foundational evaluation/selection item under LLP-DEC-004 and is now resolved by LLP-DEC-011. V0-003A–D and V0-002B approvals are recorded in LLP-DEC-012; the PowerSync evaluation authorization is recorded in LLP-DEC-013; the subsequent architecture/governance approvals are recorded in LLP-DEC-014. OQ-006 split into OQ-006 (conceptual, A) and OQ-006b (implementation, B). OQ-003 is resolved; OQ-004 and OQ-011 stay in A. The first draft's A/B/C priority labels are retired.
