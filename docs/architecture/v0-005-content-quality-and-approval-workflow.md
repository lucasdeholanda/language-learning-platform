# V0-005 — Content Quality and Approval Workflow

Work item: LLP-ARCH-018 — V0-005 content review workflow proposal
Status: **Approved governance baseline — policy decisions recorded; not operational until reviewer recruitment, rights clearance and operational controls are confirmed**
Ticket: V0-005 · Date: 22/12/2026
Related: LLP-DEC-009, LLP-DEC-012, LLP-DEC-014, LLP-DEC-016; V0-003D; V0-007; OQ-008/OQ-009/OQ-011/OQ-012/OQ-014

## 1. Purpose and boundary

Define an auditable content lifecycle that keeps schema validity, linguistic quality, pedagogical suitability, assessment validity and rights clearance as distinct approval gates. This proposal operationalizes the gate structure in LLP-DEC-009 and the immutable review records required by V0-003D.

This document does not name or assume that any reviewer has been recruited or is available, approve any existing content, clear any source/license, select an authoring tool/format, or authorize publication. Lucas approved this workflow as a governance baseline under [LLP-DEC-014](../decisions/architecture-contract-approvals.md), then approved the initial operating policy under [LLP-DEC-016](../decisions/LLP-DEC-016-content-governance-for-v0-007.md). Lucas is the initial author and sole release authority; the project will seek one qualified English-language educator/teacher, volunteer or paid per batch. The reviewer may cover only gates supported by demonstrated qualifications, with separate records per gate. Friends/girlfriend are pilot learners, not presumed reviewers. The workflow is not operational until an actual reviewer and availability are confirmed, each source/asset has rights clearance, and reviewer-record access/retention and dispute handling are documented. OQ-008, OQ-009 and OQ-011 remain partially resolved; OQ-012 is resolved for initial varieties; OQ-014 remains open for learner privacy/legal requirements.

## 2. Required principles

1. Review targets an immutable content version or release candidate, never a floating mutable draft.
2. Every required gate has its own outcome and evidence. One gate cannot substitute for another.
3. Approval is version-specific. A meaning-changing revision invalidates affected prior approvals and requires re-review.
4. Rejection is a valid terminal outcome for that version; revision creates a new version linked to the rejected one.
5. Unknown rights are not permission. Missing reviewer qualification is not a pass.
6. A content item cannot enter a release unless all required gates have explicit passing review records and dependencies are compatible.
7. AI-generated or transformed material is untrusted until it completes the same applicable gates; provenance includes source and transformation lineage.
8. Historical attempts remain linked to the exact content version/release they used.

## 3. Separate approval gates

| Gate | Purpose | Minimum review evidence | Responsible role (role only; availability open) |
|---|---|---|---|
| Schema/technical validation | Content conforms to declared structure, required fields, references and runtime constraints | Validator/tool version, exact content version, diagnostics, pass/fail result | Content/tooling maintainer or automated validator owner |
| Linguistic review | Language correctness, naturalness, target variety, accepted variants, translation and audio/text alignment | Reviewed artifact/version, target language/variety, reviewer qualification, issues and disposition | Qualified target-language linguist/educator |
| Pedagogical review | Learning objective, progression, explanation, examples, cognitive demand and learner appropriateness | Objective and rationale, learner level/context, reviewer comments and disposition | Qualified language educator/pedagogy reviewer |
| Assessment-validity review | Task supports its claimed construct/mode, scoring/rubric and evidence interpretation | Construct rationale, task/conditions, scoring/rubric version, limitations and reviewer disposition | Qualified assessment reviewer; may require domain educator |
| Rights/licensing review | Source material, transformations, media and distribution rights permit intended use | Source/provenance record, license/permission reference, permitted use/territory/term, restrictions and disposition | Rights holder, authorized source owner or qualified legal reviewer as required |

Automated schema checks can establish structural validity only. They cannot approve linguistic, pedagogical, assessment or rights suitability.

## 4. Proposed lifecycle

~~~text
Draft
  -> Schema validation
  -> Review pending (linguistic / pedagogical / assessment / rights gates)
       -> Rejected (revise into a new immutable version)
       -> Changes requested (new version, prior review retained)
       -> All required gates passed
  -> Release candidate
  -> Release manifest validation
  -> Approved release
  -> Published/available to clients under compatibility policy
~~~

An item may be exempt from a gate only where an explicit, documented applicability rule says the gate does not apply; absence of a reviewer is never an exemption. Exemptions must include rationale and an accountable approver.

## 5. Review record

Each review record follows V0-003D and identifies:
- unique review-record ID;
- exact content-version/release ID and content hash or immutable source revision;
- gate type and gate-policy version;
- reviewer role and identity reference, with qualification evidence where relevant;
- decision: pass, changes requested, reject, or not applicable with rationale;
- reviewed artifacts (text, audio, answer key, rubric, metadata, transformed source) and versions;
- evidence/checklist and rationale, including unresolved limitations;
- timestamp and review-tool/process version where material;
- supersession/revision link if the content or decision changes.

Do not store unnecessary reviewer personal data; OQ-014 applies to identity and retention.

## 6. Independence and disagreement

- A reviewer should not approve a gate solely because another gate passed.
- A single person may hold multiple qualified roles only where qualification and conflict-of-interest considerations are documented; each gate still has a separate decision record.
- A material disagreement returns the gate to changes-requested or escalated status; do not average contradictory judgments into a pass.
- If a required reviewer is unavailable, the item remains blocked from release. Do not silently lower the standard or substitute an unqualified reviewer.
- Appeals/re-review create new records linked to the original decision; history is retained.

## 7. Versioning and release rules

- Any meaning-changing edit creates a new immutable content version.
- Prior review records remain attached to the version reviewed; they do not automatically transfer to a new version.
- A release manifest includes exact content-version IDs and all required review records.
- A release fails if any included version is rejected, withdrawn, incompatible, missing a required gate or has unresolved rights.
- A later correction creates a new version and release; prior attempts retain their original release reference.
- Withdrawal prevents future delivery as specified by release policy but does not rewrite history; V0-004 governs evidence correction/invalidation consequences.

## 8. Minimum workflow examples

| Scenario | Required result |
|---|---|
| JSON/YAML parses but translation is unnatural | Schema gate passes; linguistic gate fails/requests changes; not releasable |
| Content is linguistically correct but teaches an unsupported rule | Linguistic pass does not replace pedagogical review; not releasable until pedagogy gate passes |
| Multiple-choice item has ambiguous key | Assessment-validity gate requests changes or rejects; no accepted evidence from unresolved item |
| AI-generated explanation has no source/transform provenance | Provenance incomplete; review remains pending; no release |
| Corpus excerpt has unknown redistribution rights | Rights gate fails/pending; do not distribute |
| Typo correction changes meaning of an accepted answer | New content version; affected assessment review repeated; historical attempts preserved |
| Reviewer unavailable | Remain blocked; no assumed approval or fabricated reviewer identity |

## 9. Availability and governance constraints

Before V0-007 implementation or content release/production commitments:
- identify and recruit an actual reviewer; confirm qualifications, availability, capacity and compensation/arrangement where relevant;
- establish who can authorize release and who can resolve disputes;
- establish permitted content sources and licensing under OQ-009;
- establish target pt-BR/en-US varieties and coverage under OQ-012;
- complete research/linguistic validation requirements under OQ-011;
- document reviewer-record access and retention using the minimum-data policy in LLP-DEC-016; learner-data privacy/retention remains separately open under OQ-014.

These are external/owner prerequisites, not assumptions this proposal can close.

## 10. Relationship to other contracts

- V0-003D defines immutable content versions, release manifests and version-specific review provenance.
- V0-003B requires exact assessment/rubric provenance and prohibits unsupported evidence.
- V0-004 defines evidence quality, correction and invalidation after defects are found.
- V0-007 may prototype an authoring/build pipeline only after review roles, rights and approval workflow are sufficiently resolved.
- OQ-008/OQ-009/OQ-011 remain partially resolved with operational prerequisites open; OQ-012 is resolved for the initial target varieties; OQ-014 remains open for learner-data privacy/legal requirements.

## 11. Status

Architecture review is recorded in [LLP-ARCH-019](v0-004-v0-011a-v0-005-architecture-review.md): PASS WITH CONDITIONS. Lucas approved the governance baseline under LLP-DEC-014 and initial policy decisions under LLP-DEC-016. Gate categories are already approved by LLP-DEC-009. The initial release authority is Lucas, but this does not waive any gate. This document does not claim the workflow is operational. V0-007 implementation and content release remain blocked until qualified reviewer availability, source/asset rights, bounded research validation and reviewer-record controls are resolved. No content is approved or published by this document.

## 12. Self-review and experimental pilot amendment (V0007-SELFREVIEW-APPROVED)

Lucas approved the following policy on 22/12/2026:

- Lucas may author and perform internal self-review. Each record must disclose that Lucas is both author and self-reviewer and identify the checks actually performed.
- Self-review is not independent qualified review and cannot pass or replace a required linguistic, pedagogical or assessment-validity gate. Do not label it as qualified approval.
- A content version with only self-review is **experimental**. It may be considered only for a bounded, closed pilot with clear learner disclosure that it has not received independent qualified review. Pilot observations support usability/feasibility findings only, not efficacy claims. The pilot must separately satisfy applicable privacy, consent, accessibility and operational safeguards.
- Experimental status is not a normal release, not a release-gate pass, and not permission for public launch or general distribution. Normal release remains blocked until every applicable qualified gate has a passing, version-specific record from a qualified reviewer other than the author, and rights and all other release requirements pass.
- The initial experimental batch must be restricted to the language direction and target-language material Lucas can credibly review. Assess competence separately by target language and by gate. No direction is selected by this policy amendment.
- The eventual external reviewer must have demonstrated qualifications for each gate and language they cover. An English-qualified reviewer is not automatically qualified for pt-BR; pedagogical and assessment-validity competence must also be evidenced where those gates apply.

This amendment does not establish Lucas's qualifications, recruit an external reviewer, clear sources/assets, or authorize a public/normal release. A closed pilot remains subject to its own safeguards and does not authorize personal-data synchronization.
