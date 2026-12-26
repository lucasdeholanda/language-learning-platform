# Open Questions

Status: Canonical register of undecided items, reclassified after Architectural Review 01. Owner of decisions: architect (ChatGPT) with Lucas as final authority. When a question is decided, record the decision in a new file in this folder and mark the question resolved here; do not delete it.

**Approved decisions are recorded in LLP-DEC-001 through LLP-DEC-018.** Remaining entries below are unresolved questions or partially resolved items; proposals are not approved unless a linked decision record says so.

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

V0-003A–D and V0-002B were approved under LLP-DEC-012. The PowerSync-specific evaluation authorization in LLP-DEC-013 was closed for the selected beta by LLP-DEC-018; do not run remaining PowerSync evaluation tasks for this beta. Lucas approved V0-004 and V0-011A, V0-005 as a governance baseline, npm workspaces for V0-006, and the PowerSync browser matrix as a historical evaluation target under LLP-DEC-014. Remaining PowerSync-specific execution tasks are closed/not to be run for this beta. Remaining owner gates include OQ-013 protocol acceptance, OQ-014 privacy/legal approval, OQ-016 account/business model and the operational defaults listed in LLP-DEC-018.

## A. Immediate foundational decisions

### OQ-002
**RESOLVED — Technology foundation selected, then amended for the private beta by LLP-DEC-018.** React + TypeScript + Vite PWA; application-owned Node.js 26 LTS + TypeScript + Fastify API; PostgreSQL 18.x; Vitest and Playwright remain the beta foundation. PowerSync Web is superseded for this beta. The selected host is Lucas's MacBook M1; Cloudflare Workers/D1 remains a later option. The own-sync protocol is designed in [application-owned-sync-protocol-design](../architecture/application-owned-sync-protocol-design-2026-12-26.md), but implementation remains gated. The PWA remains intended for desktop and phone browsers, installed or not. Identity provider/JWT values, client persistence/browser support, operations and privacy/legal approval remain open.

### OQ-003
**RESOLVED — Initial learner profile.** The approved profile is recorded in [LLP-DEC-002](initial-learner-profile.md): adult learners aged 18 and older; both en-US to pt-BR and pt-BR to en-US; an initial A1–A2 curriculum; broad learning goals; and self-directed study with no minimum daily commitment or fixed schedule. Minors are outside the initial scope.

Offline support is a cross-cutting requirement; specific offline capabilities and synchronization behavior remain open under [OQ-013](#oq-013). Privacy and legal requirements remain open under [OQ-014](#oq-014). Accessibility must not exclude learners; applicable standards and interface-language requirements remain open under [OQ-018](#oq-018). Initial language varieties are resolved under OQ-012; content authoring/reviewer operations and source-specific rights remain partially open under OQ-008 and OQ-009.

### OQ-004
**RESOLVED — Initial target platform.** The initial product target is a web-first, installable PWA; native app distribution is deferred until a concrete requirement justifies it. Recorded in [LLP-DEC-010](web-first-pwa.md). This selects the platform category only, not the framework, sync provider, hosting or identity provider.

### OQ-006
**RESOLVED — Conceptual learner model.** The approved conceptual model is recorded in [LLP-DEC-001](learner-model.md) and specified in [learner-model-concept](../pedagogy/learner-model-concept.md). The decision retains the nine existing dimensions as the initial organizing set, distinguishes cross-cutting constructs, subskills and learning items, and establishes evidence, assessment-mode, uncertainty, validity and freshness requirements. Detailed taxonomy and statistical treatment remain open for subsequent design and validation.

Implementation details remain deferred under [OQ-006b](#oq-006b).

### OQ-008
**PARTIALLY RESOLVED — Initial content-governance and self-review policy approved by [LLP-DEC-016](LLP-DEC-016-content-governance-for-v0-007.md).** Lucas is the initial author and may perform internal self-review, but author/self-reviewer role overlap must be disclosed and self-review does not satisfy independent qualified linguistic, pedagogical or assessment-validity gates. Self-reviewed-only versions are experimental and may be considered only for a bounded, closed pilot with explicit learner disclosure and applicable safeguards; they are not eligible for normal release or public launch. Before any normal release, every applicable qualified gate must pass with a version-specific review by someone other than the author, alongside rights clearance and all other release checks. The first experimental batch is approved for **en-US target**: Brazilian Portuguese speakers learning American English, as recorded in [LLP-DEC-017](LLP-DEC-017-first-experimental-batch-en-us.md). This scope is limited to en-US target-language material Lucas can credibly review; it does not authorize pt-BR-target content or establish qualification for pedagogical/assessment gates. LLP-V0-007-QUALIFICATION-001 records Lucas's self-reported fluency, informal teaching experience, and no formal teacher training; no certificate, CEFR rating or standardized score was mentioned. He reports mixed English-variety exposure, predominantly American, acquired informally through internet content, series, films and songs. This supports en-US as a reasonable first-batch target but is not a verified en-US competence level or teaching qualification; no pedagogical or assessment-validity qualification is inferred. The competence record is [here](../architecture/v0-007-initial-author-competence-and-batch.md). The A1-01 basic-personal-introductions objective and 36-item blueprint are [here](../pedagogy/a1-01-basic-personal-introductions-batch-design.md). Still open: identify an independent en-US reviewer, verify language-specific and gate-specific qualifications/availability, cover assessment-validity expertise where needed, clear sources/assets, and operationalize the workflow. The A1-01 blueprint now includes an explicit item-level checklist for qualified review of en-US usage, contractions, first-meeting language, question phrasing, origin/residence distinctions, language expressions, closings and dialogue pragmatics. An English-qualified reviewer is not presumed qualified to review pt-BR. The girlfriend and friends remain pilot learners, not presumed qualified reviewers. V0-007 is specified, but implementation and normal release remain blocked.

### OQ-009
**PARTIALLY RESOLVED — Source strategy approved by [LLP-DEC-016](LLP-DEC-016-content-governance-for-v0-007.md).** Prefer original self-authored content; use dictionaries/references for fact-checking, not copied expression. Public-domain and Creative Commons material may be used only after source-specific rights and license conditions are verified. Still open: verify each source/asset used in the initial content set and record provenance, permissions and restrictions. No source is blanket-cleared.

### OQ-011
**PARTIALLY RESOLVED — Initial validation approach approved by [LLP-DEC-016](LLP-DEC-016-content-governance-for-v0-007.md).** Use the existing targeted narrative review as a baseline, audit sources/methods material to the first curriculum decisions, and supplement with qualified review of actual content. The existing review at [brazilian-portuguese-american-english-review](../research/brazilian-portuguese-american-english-review.md), with [references](../research/references.md), is not systematic; some full texts/methods remain unaudited and evidence is asymmetric between directions. Qualified reviewer recruitment and the bounded audit remain pending. Do not claim proven effectiveness.

### OQ-012
**RESOLVED FOR INITIAL SCOPE — [LLP-DEC-016](LLP-DEC-016-content-governance-for-v0-007.md).** Target contemporary, broadly understood en-US and pt-BR. Accept legitimate regional variants and record meaningful variation; do not teach a local preference as universal. Initial TTS choices should align with these varieties when separately specified. Comprehensive regional coverage is not promised.

### OQ-013
**RESOLVED IN DIRECTION; PROTOCOL DESIGN PUBLISHED, ACCEPTANCE OPEN — Local-first with backend synchronization remains approved by [LLP-DEC-003](local-first-synchronization.md).** Lucas selected Mac-hosted application-owned Node/Fastify sync + PostgreSQL for the private beta in [LLP-DEC-018](LLP-DEC-018-mac-hosted-application-owned-sync-private-beta.md), superseding the conditional PowerSync selection in DEC-011 for this scope. The protocol design covers stable identity, strict JWT validation, idempotent uploads, durable acknowledgements, ordered pull checkpoints, conflicts, recovery and migration. Remaining: Lucas's JWT trust values and account mapping; confirmation of Tailscale access, downtime, off-device backups and synthetic-only data; browser/local durability matrix; conflict UX and protocol acceptance tests. See [protocol design](../architecture/application-owned-sync-protocol-design-2026-12-26.md) and [offline-first-requirements](../architecture/offline-first-requirements.md). OQ-014 remains a hard gate before personal data.

### OQ-014
**Privacy principles — OPEN.** Data collected, retention, third-party sharing, applicable laws, consent, access, deletion and portability require owner decisions and legal input before synchronizing personal learner data. [LLP-DEC-016](LLP-DEC-016-content-governance-for-v0-007.md) decides only to minimize reviewer-record personal data and retain the minimum identity/qualification/gate/decision/evidence/timestamp needed for accountability. Reviewer-record access and retention details still need operational documentation; this does not resolve learner privacy.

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

Moved to A: OQ-008, OQ-009, OQ-012, OQ-013 (now "requirements"), OQ-014 (now "principles"), OQ-019. Moved to B: OQ-005, OQ-007, OQ-010, OQ-015, OQ-017, OQ-018. Moved to C: OQ-001, OQ-016. OQ-002 moved to A as an active foundational evaluation/selection item under LLP-DEC-004 and was initially resolved by LLP-DEC-011, then amended for the private beta by LLP-DEC-018. V0-003A–D and V0-002B approvals are recorded in LLP-DEC-012; the historical PowerSync evaluation authorization is recorded in LLP-DEC-013 and closed for the beta by LLP-DEC-018; the subsequent architecture/governance approvals are recorded in LLP-DEC-014. OQ-006 split into OQ-006 (conceptual, A) and OQ-006b (implementation, B). OQ-003 is resolved; OQ-004 and OQ-011 stay in A. The first draft's A/B/C priority labels are retired.
