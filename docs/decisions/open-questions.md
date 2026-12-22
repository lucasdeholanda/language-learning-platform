# Open Questions

Status: Canonical register of undecided items, reclassified after Architectural Review 01. Owner of decisions: architect (ChatGPT) with Lucas as final authority. When a question is decided, record the decision in a new file in this folder and mark the question resolved here; do not delete it.

**Nothing in this file is an approved decision.** Items under "Proposed decisions" are architect proposals awaiting Lucas's approval.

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

## Proposed v0 plan revision

[Architectural and backlog review — v0 Plan Revision 2](../architecture/v0-plan-revision-2.md) consolidates the second review into proposals for synchronization scope, POC technology boundaries, evidence and proficiency contracts, assessment applicability, language services, productive review, content releases, PWA delivery, backlog dependencies, verification, and the remaining pending questions.

**Status:** proposal only. It does not approve any architecture decision, close any OQ, or authorize implementation. The pending-question table in that document maps proposals to existing OQ IDs; this register remains canonical for the status of those questions. In particular, OQ-002 remains deferred as the long-term technology decision, and OQ-013 remains open until synchronization scope is explicitly selected.

## A. Immediate foundational decisions

### OQ-003
**RESOLVED — Initial learner profile.** The approved profile is recorded in [LLP-DEC-002](initial-learner-profile.md): adult learners aged 18 and older; both en-US to pt-BR and pt-BR to en-US; an initial A1–A2 curriculum; broad learning goals; and self-directed study with no minimum daily commitment or fixed schedule. Minors are outside the initial scope.

Offline support is a cross-cutting requirement; specific offline capabilities and synchronization behavior remain open under [OQ-013](#oq-013). Privacy and legal requirements remain open under [OQ-014](#oq-014). Accessibility must not exclude learners; applicable standards and interface-language requirements remain open under [OQ-018](#oq-018). Target platforms remain open under [OQ-004](#oq-004). Language varieties, content authoring, and content sources and licensing remain open under OQ-012, OQ-008 and OQ-009 respectively.

### OQ-004
**Target platforms.** Web, mobile, desktop, or a subset; and their order.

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
**Offline and synchronization requirements.** Required behavior, conflict handling, which capabilities must work offline. See [offline-first-requirements](../architecture/offline-first-requirements.md).

### OQ-014
**Privacy principles.** Data collected, retention, third-party sharing, applicable laws (for example Brazilian and US privacy law, children's data rules), and the scope and format of data portability. Needs legal input.

### OQ-019
**Repository governance.** Branching and review process, whether and when CI is introduced, who approves merges.

## B. Detailed architecture decisions

### OQ-005
**CEFR mapping method.** How internal estimates map to reported CEFR levels and how the mapping is validated. See [proficiency-framework](../pedagogy/proficiency-framework.md#external-reference-cefr).

### OQ-006b
**Learner model implementation details.** Representation, update method and storage of evidence and confidence. Follows [OQ-006](#oq-006). Not to be designed until the conceptual model is decided.

### OQ-007
**Review scheduling approach.** Which algorithm family, and how it is validated against learner data (an E4 hypothesis; see [learning-methods](../research/learning-methods.md#e4--product-hypotheses-requiring-validation)).

### OQ-010
**AI usage and providers.** Which capabilities use AI, which providers, hosted vs on-device, cost limits. See [ai-integration-principles](../architecture/ai-integration-principles.md).

### OQ-015
**Speech technology.** Speech recognition and synthesis capabilities, accuracy for the target accents, offline need (ASR assessment is E3).

### OQ-017
**Evaluation of effectiveness.** How the product will be shown to improve proficiency (study design, external measures). See [assessment-and-evidence](../research/assessment-and-evidence.md).

### OQ-018
**Accessibility and interface language.** Accessibility standards to meet; UI language(s).

## C. Deferred

### OQ-001
**License.** Which license applies? Not assumed; no LICENSE file exists. Owner: Lucas.

### OQ-002
**Final technology selection.** Languages, frameworks, storage and hosting. Nothing selected. A POC-only technology proposal may be considered separately; it does not resolve this long-term question.

### OQ-016
**Accounts and business model.** Authentication, pricing, funding. Out of scope until decided.

## Reclassification from the first draft

Moved to A: OQ-008, OQ-009, OQ-012, OQ-013 (now "requirements"), OQ-014 (now "principles"), OQ-019. Moved to B: OQ-005, OQ-007, OQ-010, OQ-015, OQ-017, OQ-018. Moved to C: OQ-001, OQ-002, OQ-016. OQ-006 split into OQ-006 (conceptual, A) and OQ-006b (implementation, B). OQ-003 is resolved; OQ-004 and OQ-011 stay in A. The first draft's A/B/C priority labels are retired.
