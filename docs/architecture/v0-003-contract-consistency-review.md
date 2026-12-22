# V0-003A–D — Independent Contract Consistency Review

Review ID: LLP-ARCH-012
Date: 22/12/2026
Reviewer: ChatGPT (independent architecture review)
Scope: V0-003A core entities/identifiers; V0-003B assessment/attempt/evidence; V0-003C proficiency/uncertainty/aggregation; V0-003D content versioning/releases.
Status: **PASS WITH CONDITIONS — no internal blocker found; V0-003A–D approved by Lucas under LLP-DEC-012; listed hard dependencies remain mandatory.**

## 1. Review method

Reviewed the four contract documents against one another and against LLP-DEC-001, LLP-DEC-003, LLP-DEC-008, LLP-DEC-009, LLP-DEC-011, the learner-model concept, proficiency framework, assessment/evidence requirements, offline-first requirements and the approved V0 ticket dependencies.

Checks:
- entity terminology and ownership;
- source facts versus derived state/cache;
- stable identity and idempotent transfer;
- attempt/evidence provenance and immutability;
- evidence eligibility and estimate derivation;
- content/assessment/rubric/policy version references;
- correction, invalidation and historical interpretation;
- local-first, privacy and technology boundaries;
- open questions and sequencing.

This is a document-level architecture review, not implementation verification, pedagogy/linguistic validation, legal review, security assessment or statistical validation.

## 2. Findings

### Significant

**S-01 — Identity lifecycle remains intentionally unresolved.**
- Evidence: V0-003A requires stable learner identity distinct from device and credentials, while account linking, anonymous-to-account transition, shared devices, recovery, merge and deletion remain open.
- Risk: an implementation that invents these semantics can leak records across learners or make offline records impossible to reconcile.
- Required action: keep OQ-016 and OQ-014 as hard gates for real learner identity and personal-data synchronization. OQ-013 must define stable device/record identity and reconciliation before sync implementation.
- Disposition: acceptable for a contract proposal; blocks identity/sync implementation until resolved.

**S-02 — Evidence eligibility depends on V0-004 and V0-011A.**
- Evidence: V0-003B and V0-003C explicitly defer independence/quality/correction policy to V0-004 and dimension/mode applicability to V0-011A.
- Risk: estimates cannot be implemented correctly by assuming every scored response is eligible or by propagating evidence to every associated dimension.
- Required action: preserve hard dependencies in tickets; no estimate implementation before those contracts are approved.
- Disposition: acceptable; blocks estimate implementation until prerequisites are approved.

**S-03 — Content approval and release authority are not yet operationally assigned.**
- Evidence: V0-003D requires separate schema, linguistic, pedagogical, assessment-validity and rights gates, but reviewer roles, availability and release authority remain OQ-008/OQ-009/OQ-011.
- Risk: a technically valid release could be mistaken for educationally approved content.
- Required action: retain V0-005/V0-007 gates and prohibit publication of unreviewed content.
- Disposition: acceptable; blocks content-release implementation/production.

**S-04 — PowerSync does not settle domain sync semantics.**
- Evidence: LLP-DEC-011 selects PowerSync subject to a mandatory synthetic-data acceptance gate; V0-003A/B preserve stable source identities and append-only evidence; OQ-013 and OQ-014 remain open.
- Risk: treating replication as authorization, conflict policy, evidence validation or privacy compliance.
- Required action: define application-owned authorization, validation, idempotency, rejection/recovery, identity isolation and domain conflict rules in OQ-013; pass the PowerSync gate; resolve OQ-014 before personal data.
- Disposition: acceptable; blocks sync implementation and personal-data sync.

### Minor

**M-01 — “Review state” requires a precise target and mutation model.**
- V0-003A keeps review state separate from evidence and estimates, but its target identity and event/history model depend on OQ-007 and OQ-013.
- Action: specify target granularity, scheduler policy version and whether state is a snapshot or derived projection before V0-009/V0-013 implementation.

**M-02 — Clock provenance is required but not operationally specified.**
- V0-003B preserves performance-observed and server-received times separately, but clock trust/reconciliation remains OQ-013.
- Action: do not use client wall-clock alone as authoritative ordering for conflict resolution or scheduling.

**M-03 — Content withdrawal and historical evidence treatment need a concrete correction policy.**
- V0-003D correctly separates withdrawal from historical rewriting; affected evidence treatment depends on V0-004.
- Action: define whether affected observations are invalidated, rescored or retained with a limitation before content pipeline release.

**M-04 — Content compatibility is specified as a relation, not a versioning algorithm.**
- V0-003D requires compatibility declarations but leaves ranges/migration/rollback open.
- Action: define supported client/release/data combinations in V0-007/V0-025 before enabling updates.

### Observations

**O-01 — Good separation of source, derived and cached data.** V0-003A's ownership model is consistent with rebuildable estimates and durable source observations.

**O-02 — No statistical model is smuggled in.** V0-003C avoids arbitrary numeric confidence, unsupported weights, automatic forgetting and unvalidated CEFR mapping.

**O-03 — Content governance gates remain distinct.** V0-003D aligns with LLP-DEC-009 and does not equate schema validity with linguistic or pedagogical approval.

**O-04 — Technology independence is preserved.** The four contracts do not prescribe React, Fastify, PostgreSQL, PowerSync, schema serialization or ORM structure.

## 3. Cross-contract consistency matrix

| Concern | V0-003A | V0-003B | V0-003C | V0-003D | Result |
|---|---|---|---|---|---|
| Stable IDs | Domain identity requirements | Attempt/observation IDs | Estimate/policy traceability | Content/version/release IDs | Consistent; generator open |
| Historical provenance | Exact version references | Attempt and scoring provenance | Evidence/policy input traceability | Immutable content/release references | Consistent |
| Append-only evidence | Source/derived distinction | Explicit append-only observations | Rebuild without mutation | Corrections preserve old versions | Consistent |
| Performance vs estimate | Separate entities | Raw observations/outcomes | Derived inference/uncertainty | Exact content context | Consistent |
| Insufficient evidence | No eligible evidence | Evidence eligibility/provenance | Explicit insufficient state | Content validity/version context | Consistent |
| Assistance/dependence | Evidence source identity | Conditions and retry context | No automatic independence | Assessment/rubric version | Consistent; V0-004 dependency |
| Local-first sync | Stable learner/device/record IDs | Idempotent observations | Derived state rebuildable | Immutable release references | Consistent; OQ-013 open |
| Approval gates | Review record entity | Scoring/applicability status | Eligibility dependency | Separate content gates | Consistent |
| Privacy | Lifecycle remains open | Response minimization | Learner data implications | Provenance/retention constraints | Consistent; OQ-014 blocks |

## 4. Blockers and implementation readiness

No internal contradiction requires rewriting the four contracts before owner review. The four contracts were subsequently approved by Lucas under LLP-DEC-012. The following remain hard implementation blockers:
- OQ-013 detailed identity/synchronization/API/conflict/recovery contract;
- OQ-014 privacy/legal requirements before personal learner-data synchronization;
- OQ-016 account/identity lifecycle where accounts are needed;
- V0-004 evidence quality, independence and correction policy;
- V0-011A applicability contract;
- OQ-008/OQ-009/OQ-011 content governance, sources, rights and qualified review where content is released.

The PowerSync acceptance gate in LLP-DEC-011 is also mandatory before implementing the selected sync engine. It is a synthetic-data, isolated, non-production evaluation only; no cloud resources or CI.

## 5. Conclusion

**PASS WITH CONDITIONS.** The four contracts are mutually consistent at the requested domain/architecture level and preserve the approved conceptual learner model. They avoid premature schema, API, statistical, authoring-format and UX decisions. No blocker-level contradiction was found.

This conclusion is not pedagogical or linguistic validation, statistical validation, privacy/legal clearance, or authorization to implement. Lucas approved V0-003A–D and V0-002B under LLP-DEC-012. The significant findings S-01–S-04 remain hard dependencies; the approval does not waive them.


## 6. Owner approval update (22/12/2026)

Lucas approved V0-003A–D as the canonical domain/evidence/content contracts and approved V0-002B architecture/package boundaries. See [LLP-DEC-012](../decisions/architecture-contracts-and-boundaries.md). The four significant findings remain hard dependencies; they are not waived by contract approval. V0-006 design is unlocked, but implementation is not.
