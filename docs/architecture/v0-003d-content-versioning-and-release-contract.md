# V0-003D — Content Versioning and Release Contract

Status: **Approved canonical contract — LLP-DEC-012; implementation remains gated by listed dependencies**
Ticket: V0-003D · Date: 22/12/2026
Related: LLP-DEC-007, LLP-DEC-009, LLP-DEC-011; V0-003A/B; OQ-008, OQ-009, OQ-012, OQ-013, OQ-014

## 1. Purpose and boundary

Defines stable content identity, immutable versions, release identity, provenance, validation/approval status and compatibility requirements. It protects historical attempt/evidence meaning. It does not select authoring format, content tool, build pipeline, hosting, artifact schema or migration implementation.

## 2. Identity model

- **Content identity:** stable identity of a logical learning item, activity, assessment, rubric, media asset or governed object.
- **Content version:** immutable revision of that logical object.
- **Release:** immutable identified set of compatible content versions.
- **Source provenance:** origin, authoring source, transformation/build lineage and rights references.
- **Validation record:** a particular gate's review of an exact version/release.

Logical content ID remains stable across corrections. Each meaning-changing correction creates a new content-version ID. A release ID identifies an exact version set, never a floating latest pointer.

## 3. Required version metadata

Each content version MUST carry or resolve to:
- stable logical content ID and immutable version ID;
- content type and declared language configuration/variety;
- schema/contract version;
- source provenance and transformation/build lineage;
- author/editor provenance where available and permitted;
- creation/revision timestamp and source revision reference;
- dependencies on exact content versions (activity-to-assessment, prompt-to-rubric, text-to-audio);
- validation/approval records targeting the exact version;
- status (draft, review-pending, approved, rejected, withdrawn, superseded);
- compatibility declarations or explicit Open status.

Encoding and author identity/privacy treatment remain Open.

## 4. Release requirements

A release MUST:
1. Have a stable release ID and immutable manifest of exact content-version IDs.
2. Declare content schema/contract version and compatibility requirements.
3. Identify language configurations and included coverage.
4. Reference required validation/approval records for each included version.
5. Distinguish schema, linguistic, pedagogical and assessment-validity approval; one gate cannot substitute for another (LLP-DEC-009).
6. Reject missing, incompatible or withdrawn dependencies.
7. Carry provenance/build metadata sufficient to trace artifacts to sources.
8. Be immutable after publication; correction creates new version and release.
9. Preserve historical manifests for interpreting prior attempts, subject to privacy/retention policy.
10. Declare limitations and unsupported client/content compatibility.

Parsing/schema validity alone MUST NOT imply release approval. Approval is version-specific and evidence-backed.

## 5. Historical interpretation

- Every attempt references exact activity/content release and assessment/rubric versions used.
- Updating a prompt, accepted answer, explanation, translation, audio, rubric or scoring rule does not silently change historical attempts.
- Correction creates a new version; old version and review history remain identifiable.
- A defective version may be withdrawn from future delivery, but withdrawal does not rewrite historical use. Linked correction/invalidation policy governs affected evidence.
- Rescoring under a corrected rubric is a new interpretation with scorer/policy/version provenance, not mutation of original observation.

## 6. Compatibility

Compatibility is a declared relation among client/app version, content schema version, release, persisted learner-record schema/version and assessment/scoring/rubric contract version.

A release/client MUST NOT activate when required compatibility is absent or known unsafe. Unsupported/withdrawn/partial-download behavior must be explicit. Learner evidence MUST NOT be silently discarded to complete an update.

Compatibility ranges, migrations, rollback and active-session update policy remain Open and must be designed before release implementation (V0-007/V0-025).

## 7. Review/approval provenance

Validation records are immutable and identify:
- unique review-record ID and exact version/release target;
- gate type (schema, linguistic, pedagogical, assessment validity, rights/licensing or other approved gate);
- reviewer role/identity reference and relevant qualification evidence;
- decision, rationale, evidence/artifacts reviewed and timestamp;
- review-tool/process version where material;
- supersession/revision links if content or decision changes.

Workflow, qualified reviewer availability, role ownership and rights-review process remain OQ-008/OQ-009/OQ-011. No current content is implied to have passed.

## 8. Provenance and licensing

Provenance identifies source and transformations. Permission/license references are retained where applicable. Unknown or incompatible rights MUST NOT be treated as distribution clearance. OQ-009 remains open; this contract grants no external-content permission.

## 9. Synthetic examples

- **Typo correction:** old attempt remains linked to content version 1; corrected version 2 enters a later release.
- **Defective answer key:** withdraw affected version from future delivery; create corrected version/release; append correction record; preserve original responses.
- **Incompatible client:** do not activate unsupported release or silently migrate/delete learner records; expose explicit incompatibility and follow approved recovery policy.

## 10. Open decisions

Authoring/schema/build tooling (V0-007); reviewer roles/workflow/release authority (V0-005/OQ-008); rights/licensing (OQ-009); varieties (OQ-012); compatibility/migration/rollback (V0-025/OQ-013); retention/erasure (OQ-014); artifact/manifest serialization.

## 11. Status

Architecture review is recorded in [V0-003A–D independent consistency review](v0-003-contract-consistency-review.md). Approved by Lucas under LLP-DEC-012. Implementation remains blocked by the hard dependencies and owner gates listed in this contract and LLP-ARCH-012. No content pipeline, release tooling, bulk authoring or deployment is authorized.
