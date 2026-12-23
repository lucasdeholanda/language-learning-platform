# V0-007 — Content Authoring and Build Pipeline Specification

Work item: LLP-V0-007-READINESS-001 — Content authoring and build pipeline readiness
Status: **Design specification — implementation blocked by explicit prerequisites**
Date: 22/12/2026
Decision basis: LLP-DEC-009, LLP-DEC-016
Related: V0-003D, V0-005, V0-025; OQ-008/OQ-009/OQ-011/OQ-012/OQ-014

## 1. Purpose

Specify the smallest dependable workflow for creating, validating, reviewing, versioning and assembling the initial language-learning content. The initial operating context is a small, owner-led project for adult learners studying Brazilian Portuguese and American English, beginning with A1–A2 material.

The pipeline's first responsibility is not authoring convenience or volume. It is to prevent structurally invalid, linguistically unreviewed, pedagogically unsuitable, invalidly assessed or uncleared material from entering a release.

This document is a specification only. It does not implement a tool, choose a final serialization format or authoring framework, approve any content, clear any source, or authorize publication.

## 2. Initial scope and non-goals

### In scope

- Lucas as initial author and content maintainer.
- Small batches, initially planned around 30–50 items, subject to reviewer capacity.
- Original content as the default source strategy.
- Initial language configurations: en-US and pt-BR, with broadly understood contemporary usage and legitimate variants recorded.
- Explicit content identity, immutable versions, provenance and review history.
- Separate validation gates and a deterministic release-manifest build.
- Manual release authorization by Lucas.

### Out of scope

- A visual authoring CMS, collaborative editorial platform or public contribution workflow.
- Bulk content generation or bulk import.
- Automatic publishing, automatic approval or AI-as-reviewer.
- Copying dictionary, textbook, corpus or media content without verified rights.
- Audio production beyond content metadata/asset provenance needed by the content contract.
- Application runtime integration, hosting, deployment, learner accounts or synchronization.
- Any claim that the initial curriculum is comprehensive, scientifically proven or CEFR-certified.

## 3. Authoring and content model requirements

The authoring representation must be human-reviewable, diff-friendly, deterministic to validate and capable of expressing the approved V0-003D contract. The final format/tool choice is deliberately deferred until the implementation proposal and prerequisites are reviewed.

Every logical content item must have:

- a stable logical content ID;
- one or more immutable content-version IDs;
- content type and learning objective;
- target direction and language variety (en-US, pt-BR, or an explicitly justified cross-language configuration);
- declared learner level/scope, initially A1–A2 where applicable;
- content body and structured answer/key/rubric data where relevant;
- source and author provenance;
- transformation lineage for adapted or AI-assisted material;
- dependency references to exact versions (for example prompt, answer key, rubric, text and audio);
- schema/contract version;
- review and validation status for the exact version;
- limitations, accepted variants and notes needed to avoid false generalizations.

A meaning-changing edit creates a new immutable version. A correction must never silently rewrite the content used by historical learner attempts.

## 4. Provenance and source policy

Each item must identify whether it is original, adapted, public-domain, Creative Commons or otherwise licensed, and include the source/permission reference and transformation history.

Default policy:

1. Write original explanations, examples, prompts and exercises.
2. Use dictionaries and reference works to check accuracy, not as text to copy.
3. Consider public-domain or Creative Commons materials only after verifying the specific source, exact license/version, attribution requirements, adaptation rights, commercial/non-commercial restrictions, share-alike requirements and compatibility with the intended distribution.
4. Treat unknown, ambiguous or incompatible rights as a blocking state.
5. Record AI assistance and source material; AI output receives no automatic trust or approval.
6. Do not include third-party audio, images, long excerpts, textbook content or corpus examples merely because they are publicly accessible.

No blanket source clearance is implied. Rights are assessed per source and asset.

## 5. Required quality gates

The pipeline must represent the following gates independently:

| Gate | Minimum acceptance evidence |
|---|---|
| Schema/technical | Exact version, validator and schema version, diagnostics, pass/fail |
| Linguistic | Exact artifact/version, target variety, qualified reviewer reference, issues and disposition |
| Pedagogical | Objective, learner level, rationale, qualified reviewer reference, disposition |
| Assessment validity | Construct/task/scoring rationale, answer/rubric version, qualified reviewer reference and limitations |
| Rights/licensing | Source/asset provenance, permission/license evidence, intended use and restrictions, rights disposition |

One gate cannot substitute for another. A single qualified reviewer may cover more than one role only where the qualification and any conflict considerations are recorded; each gate still receives a distinct decision. The initial teacher candidate is not presumed to be qualified for assessment-validity review without evidence.

A required gate with no available qualified reviewer remains pending and blocks release. An exemption is permitted only through an explicit applicability rule with rationale and accountable approval; reviewer unavailability is never an exemption.

## 6. Review workflow and records

The workflow is:

1. Draft a new item/version.
2. Run structural validation.
3. Submit the exact immutable version for each applicable review gate.
4. Record pass, changes requested, reject or justified not-applicable for each gate.
5. If changed, create a new version and retain prior records.
6. Assemble a release candidate from exact approved versions.
7. Validate manifest completeness, dependency compatibility and required gate records.
8. Obtain Lucas's explicit release authorization.
9. Preserve the immutable release manifest and its evidence.

Every review record must identify the exact target version, gate and policy version; reviewer identity reference and relevant qualification evidence; decision; rationale/evidence; timestamp; and supersession links. Store only minimum reviewer personal data, consistent with LLP-DEC-016. Access and retention details must be documented before the workflow is operational.

Material disagreement blocks the affected gate. The item returns for revision or an explicitly documented re-review; contradictory judgments must not be averaged into approval.

## 7. Release control

Lucas is the sole initial release authority. The release process is manual and explicit.

A release manifest must include:
- stable release ID;
- exact immutable content-version IDs;
- schema/contract version;
- language configurations and declared coverage;
- exact dependencies;
- references to every required passing review record;
- source/rights provenance;
- build tool/version and reproducibility metadata;
- known limitations and compatibility declarations.

The build must fail closed if any required approval is absent, pending, rejected, superseded, incompatible or has unresolved rights. Structural validation alone never authorizes release. Lucas's release authorization cannot waive a required gate. No automatic publishing or deployment is part of V0-007.

## 8. Initial content and review strategy

The initial content batch should remain deliberately small (planning estimate: 30–50 items, adjusted to reviewer capacity). Start with a coherent, narrow A1–A2 learning objective and use only the approved en-US target direction for the first experimental batch: Brazilian Portuguese speakers learning American English (LLP-DEC-017). Do not include pt-BR-target content in that batch.

Lucas authors. The project seeks one qualified English-language educator/teacher through his personal network, either volunteering or paid per batch. The person may review linguistic and pedagogical dimensions only for the language(s) and responsibilities supported by demonstrated competence. An English-qualified teacher is not automatically qualified to validate pt-BR. For bidirectional content, recruit a suitably qualified pt-BR reviewer as well, or keep the first reviewed batch within the language gates the available reviewer can genuinely cover. Additional qualified assessment expertise must be recruited when needed.

The girlfriend and friends can provide usability, clarity and feasibility feedback as pilot learners. They are not treated as qualified language/pedagogy/assessment reviewers by virtue of being learners or friends. Their feedback does not satisfy approval gates or establish efficacy.

## 9. Research and variety constraints

Use the existing targeted narrative review as the initial research baseline, with a bounded audit of the sources/methods that materially support the first curriculum decisions. Supplement with qualified review of actual content. Record uncertainty and evidence gaps. Do not describe this as a systematic review or claim proven learning effectiveness.

Use contemporary, broadly understood en-US and pt-BR. Record meaningful regional variants and accept them when linguistically appropriate. Avoid teaching a local preference as the only correct form. Initial TTS voice choices, when separately decided, should align with these varieties; this specification does not select a TTS provider or voice.

## 10. Operational prerequisites

Implementation of the authoring/build pipeline and operational use of V0-005 remain blocked until:

- the actual reviewer(s) are identified and their language-specific qualifications, availability, capacity and arrangement are confirmed;
- review responsibilities are mapped to demonstrated qualifications for each target language, including assessment validity where applicable;
- source/asset rights are verified for the actual initial content set;
- the bounded research audit and qualified review requirements for the initial scope are completed;
- reviewer-record access and retention details are documented;
- release/dispute handling is written down sufficiently for consistent operation.

OQ-014 learner-data privacy/legal requirements must be resolved before personal learner data is synchronized. This content-pipeline specification does not depend on or authorize learner-data synchronization.

## 11. Acceptance criteria for a future implementation proposal

A future implementation proposal is acceptable only if it demonstrates:

1. Stable logical IDs and immutable content versions.
2. Human-reviewable source files and meaningful diffs.
3. Schema validation with actionable diagnostics.
4. Independent, version-specific records for all required gates.
5. Explicit provenance and source/asset rights status.
6. Deterministic release manifests with exact dependency versions.
7. Fail-closed behavior for missing, pending, failed or unclear approvals/rights.
8. Manual Lucas release authorization; no automatic publication.
9. Reproducible build output with tool/version metadata.
10. Historical versions and review records remain intact after edits.
11. Tests cover invalid schema, missing reviewer, missing rights, failed gate, changed version, missing dependency and valid release.
12. No learner personal data or production deployment is introduced by the pipeline.

## 12. Deferred design choices

A later implementation proposal must recommend, with tradeoffs, the simplest suitable authoring representation, schema/validation tooling, directory organization, versioning mechanics, manifest format and local build command. It must reuse the repository's approved stack where relevant and avoid introducing unnecessary services or dependencies.

No CMS, database, cloud service, package, CI workflow, authoring framework or publishing automation is selected here.

## 13. Status and next step

**V0-007 is specified at the policy and acceptance-contract level, but implementation is blocked.** LLP-DEC-016 records Lucas's seven decisions. OQ-012 is resolved for the initial target varieties. OQ-008, OQ-009 and OQ-011 have approved policy direction but retain recruitment, rights and validation prerequisites. OQ-014 remains open for learner privacy/legal requirements.

Next step: complete the operational prerequisites, then prepare a bounded implementation proposal for Lucas's review. No local runner task is required for this specification-only stage.

## 16. Self-review policy and experimental status

Under the owner-approved V0007-SELFREVIEW-APPROVED amendment to LLP-DEC-016:

- Lucas may author and record internal self-review, with author/reviewer role overlap explicitly disclosed.
- Self-review does not count as independent qualified approval and cannot satisfy required linguistic, pedagogical or assessment-validity gates.
- Versions with only self-review carry the **experimental** status. They may be considered only for a bounded, closed pilot with explicit learner disclosure and applicable pilot safeguards. They are not eligible for normal release, public launch or general distribution. Experimental status is not a passing gate or a waiver.
- Any normal release requires passing, version-specific qualified review by someone other than the author for every applicable linguistic, pedagogical and assessment-validity gate, plus rights clearance and all other release checks.
- The first experimental batch must cover only the language direction and target-language material Lucas can credibly review. Competence is assessed separately by language and gate. The first experimental batch direction is decided by LLP-DEC-017: en-US target for Brazilian Portuguese speakers. Lucas's self-reported mixed but predominantly American exposure is documented in the competence record; it is not independent verification of en-US competence. Any gate-specific competence remains to be assessed, and this decision does not satisfy independent qualified-review gates.
- A reviewer qualified for one target language is not presumed qualified for the other. Language competence alone does not establish pedagogy or assessment-validity competence.

No content format, tool, implementation, publishing automation or normal release is authorized by this policy update. The bounded closed-pilot route remains subject to V0-026 and other applicable safeguards.


## 17. Initial author competence and first batch

LLP-V0-007-QUALIFICATION-001 records Lucas's current self-report and the bounded first-batch proposal in [v0-007-initial-author-competence-and-batch](v0-007-initial-author-competence-and-batch.md).

The record is deliberately limited: Lucas describes himself as a fluent English speaker and reports informal teaching experience, but no formal teacher training. No certificate, CEFR rating or standardized score was mentioned. He reports mixed English-variety exposure, predominantly American, acquired informally through internet content, series, films and songs. This supports en-US as a reasonable first-batch target but is not a verified en-US competence level and does not establish command of US usage/variation or any teaching, pedagogical, curriculum-design or language-assessment qualification.

Lucas may author and internally self-review his own material, with author conflict disclosed. This does not satisfy independent linguistic, pedagogical, or assessment-validity gates. Self-reviewed-only content remains experimental and closed-pilot-only under LLP-DEC-016 and V0-026.

The proposed first objective is a short, predictable basic-personal-introductions exchange for pt-BR-speaking adult learners, with en-US as the sole target. The proposed batch planning target is 36 items, within the 30–50 range, distributed across model exchanges, comprehension, phrase retrieval, controlled construction, and integrated mini-dialogues. The exact composition may be reduced to preserve quality and reviewer capacity. This is a design proposal, not content approval or pilot authorization.

Lucas's self-reported mixed but predominantly American exposure is now documented and may inform internal self-review. It does not replace qualified review of en-US naturalness, usage, register, variants or answer validity. Pedagogical and assessment-validity competence remain unestablished. Independent review, rights clearance, research audit, and operational safeguards remain prerequisites for normal release.




The 36 blueprint items have been expanded into a human-reviewable draft set at [A1-01 — Basic Personal Introductions: Draft Item Set](../pedagogy/a1-01-basic-personal-introductions-draft-items.md). It includes prompts, stimuli, intended keys, candidate accepted alternatives, feedback, batch-level provenance/AI-assistance disclosure and item-level reviewer notes. The drafts are explicitly unapproved; independent qualified linguistic, pedagogical and assessment review, per-item rights clearance, technical validation and exact-version records remain outstanding. Drafting does not authorize pilot or release.

## 18. A1-01 first-batch design

The detailed first-batch blueprint is recorded in [A1-01 — Basic Personal Introductions](../pedagogy/a1-01-basic-personal-introductions-batch-design.md). It defines one narrow A1-oriented communicative objective and a 36-item planning blueprint across model exchanges, comprehension, phrase retrieval, controlled construction and integrated mini-dialogues.

Lucas reports mixed English-variety exposure, predominantly American, acquired informally through internet content, series, films and songs. This self-report supports the en-US target but is not a verified competence level or qualification. The blueprint includes an explicit item-level US-usage review checklist; qualified en-US review remains mandatory for variety-sensitive judgments. The blueprint is draft design only and does not approve content, waive independent review, clear rights, or authorize a pilot or release.
