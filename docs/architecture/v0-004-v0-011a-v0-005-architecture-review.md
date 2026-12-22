# V0-004, V0-011A and V0-005 — Independent Architecture Review

Review ID: LLP-ARCH-019
Date: 22/12/2026
Reviewer: ChatGPT (architecture consistency review)
Scope: V0-004 evidence quality/independence/correction; V0-011A dimension/mode/channel applicability; V0-005 content quality/approval workflow.
Status: **PASS WITH CONDITIONS — no blocker-level contradiction found; owner decisions and external prerequisites remain.**

## 1. Review method

Reviewed each proposal against LLP-DEC-001, LLP-DEC-006, LLP-DEC-008, LLP-DEC-009, LLP-DEC-012, V0-003A–D, the proficiency framework, learner-model concept, assessment/evidence requirements and V0 ticket dependencies.

Checks: terminology and scope; source versus derived state; correctness versus validity/quality/independence; evidence eligibility and correction; dimension/mode/channel separation; current audio/recording restrictions; content approval gates; immutable version/review provenance; privacy/identity and open-question boundaries.

This is a document-level architecture review and internal pedagogical consistency check. It is not external educator/linguist validation, legal review, statistical validation, security assessment or implementation verification.

## 2. Findings

### Significant

**S-01 — Applicability proposal has material product-scope consequences.**
- Evidence: V0-011A marks writing, speaking and fluency as not currently supportable under existing review/audio/measurement gates; pronunciation production is not currently supportable, while perception may be partial.
- Risk: these limitations may be mistaken for a final product decision to exclude those capabilities from V0, or the reverse: a broad nine-dimension model may imply support that is not implemented.
- Required action: Lucas must approve the applicability contract and confirm the intended V0 support claims before V0-011 implementation or learner-facing claims. UX and interface presentation remain separately owner-approved.
- Disposition: acceptable as a clearly labelled proposal; blocks V0-011 implementation and relevant UX claims.

**S-02 — Content review roles and availability are unresolved.**
- Evidence: V0-005 defines distinct review gates and role requirements but does not name or confirm qualified reviewers, rights authority or release owner.
- Risk: workflow documentation could be mistaken for an operationally staffed process, allowing technically valid but unreviewed/unauthorized content to be released.
- Required action: resolve OQ-008/OQ-009/OQ-011/OQ-012, confirm reviewer qualifications/availability and rights, and assign release authority before V0-007/content release.
- Disposition: acceptable proposal; blocks V0-007 release workflow and production content.

**S-03 — Evidence eligibility depends on policy approval and privacy limits.**
- Evidence: V0-004 defines qualitative validity/quality/dependence and append-only correction requirements, but deliberately leaves policy versions, detailed eligibility thresholds, response retention and identity/clock reconciliation open.
- Risk: implementation could invent eligibility semantics or retain response content without privacy approval.
- Required action: Lucas must approve the V0-004 contract before implementation; OQ-014 privacy decisions and OQ-013 identity/clock reconciliation remain hard prerequisites where applicable. V0-004 and V0-011A must both be approved before estimate/evidence-eligibility implementation.
- Disposition: acceptable proposal; blocks evidence eligibility and estimate implementation.

### Minor

**M-01 — Eligibility is target-inference-specific.** V0-004 correctly allows one observation to be supported for a narrow inference and unsupported for a broader one. Implementers must preserve this scope in policy keys/records; a single global valid/invalid flag would violate the contract.

**M-02 — Semantic duplicate detection is intentionally unresolved.** Stable-ID/payload equality supports transport idempotency; similar payloads with distinct IDs are only candidate semantic duplicates. Do not introduce fuzzy auto-deduplication without a reviewed policy.

**M-03 — Recall in receptive dimensions needs task-level precision.** V0-011A's reading/listening recall examples must remain retrieval of content meaning/details, not an assumption that memorizing one text establishes broad reading/listening proficiency.

**M-04 — Rights review needs a jurisdiction/use-specific scope.** V0-005 correctly leaves rights open, but future approval records must capture intended distribution, territory, duration and transformations where relevant.

### Observations

- V0-004 separates outcome, validity, quality, independence, eligibility and provenance; it avoids a universal numeric quality score.
- V0-004 distinguishes transport duplicates from semantically repeated attempts and preserves source observations through correction.
- V0-011A corrects the original conflation of assessment mode, skill/dimension and response channel.
- V0-011A does not treat typed multiple-choice input as writing evidence or TTS playback as speaking evidence.
- V0-011A respects the no-recording/no-ASR boundary and leaves productive assessment support open.
- V0-005 keeps schema, linguistic, pedagogical, assessment-validity and rights gates distinct and aligns review records with V0-003D.

## 3. Cross-contract consistency

| Concern | V0-003A–D | V0-004 | V0-011A | V0-005 | Result |
|---|---|---|---|---|---|
| Stable identity/provenance | Stable source IDs and exact versions | Uses attempt/observation identity and provenance | Uses task/construct provenance | Review records target immutable versions | Consistent; OQ-013/016 open |
| Evidence validity/eligibility | Defers quality/applicability policies | Defines qualitative classifications and correction | Defines permitted inference paths | Assessment review gate required | Consistent; approval pending |
| Source immutability | Append-only observations and versioned content | Correction/supersession records | No estimate from unsupported paths | New content version re-review | Consistent |
| Assessment mode/channel | Separate assessment mode and response channel | Captures assistance/response conditions | Explicitly separates mode from channel | Reviews exact task/scoring artifacts | Consistent |
| Productive assessment | Scoring provenance required | Human review absent validated automation | Writing/speaking support conditional/unavailable | Qualified reviewers required | Consistent; no recording/ASR assumed |
| Privacy/rights | OQ-014/OQ-009 open | Response retention subject to OQ-014 | No learner UX/data collection authorization | Rights and reviewer privacy remain open | Consistent; external gates remain |

## 4. Readiness and blockers

No internal contradiction requires rewriting these proposals before Lucas review. However, none is an approved implementation contract yet.

Hard dependencies retained:
- V0-004 and V0-011A approval before evidence eligibility/estimate implementation (S-03 and LLP-ARCH-012 S-02).
- V0-005 operational roles, availability, rights and source decisions before V0-007 release workflow/content release (S-02).
- OQ-013/OQ-014/OQ-016 before applicable identity, synchronization and personal-data behavior.
- Lucas approval of V0-011A before V0-011 implementation and learner-facing claims.
- Separate UX approval for visual presentation and interface interactions.

## 5. Conclusion

**PASS WITH CONDITIONS.** The proposals align with the approved learner model and V0-003A–D contracts, preserve evidence history, and do not smuggle in scoring algorithms, data schemas, unapproved recording/ASR or content rights. Significant findings S-01–S-03 remain hard dependencies and are not waived by this review.

Lucas approval is requested for V0-004, V0-011A and V0-005 as separate contract/workflow decisions. No implementation, content publication, learner-data collection, UX or release is authorized.