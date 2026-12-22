# V0-003A — Core Domain Entities and Identifiers

Status: **Contract proposal — architecture review complete; Lucas approval required before implementation**
Ticket: V0-003A · Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-003, LLP-DEC-008, LLP-DEC-011; OQ-006b, OQ-013, OQ-014, OQ-016

## 1. Purpose and boundary

This technology-neutral contract defines domain meanings, relationships, ownership and identity requirements. It is not a relational schema, API specification, ORM model, PowerSync table design or authentication decision. It preserves LLP-DEC-001's distinctions among learner, content, activity, assessment, attempt, evidence, estimate and review state.

**MUST**, **MUST NOT**, **SHOULD** and **MAY** express requirements. Anything marked Open remains undecided.

## 2. Entity glossary

| Concept | Definition | Identity and lifecycle |
|---|---|---|
| Learner | Person whose learning activity and learner model are represented. | Stable across devices and independent of credentials, email or identity-provider subject. Account lifecycle is Open under OQ-016. |
| Device installation | One browser profile/installation participating in local-first use. | Distinct from learner; has its own installation identity. Reset, revocation and shared-device rules are Open. |
| Language configuration | Declared language variety and capability set used by content/services. | Stable reference; version when behavior changes. Exact varieties remain OQ-012. |
| Language pair | Directional source-to-target learning context. | Reverse direction is a distinct configuration; never infer equivalence. |
| Dimension | One of the nine initial learner-model organizing dimensions. | Controlled identifier; taxonomy changes require versioning/review. |
| Construct | Ability/quality an assessment intends to measure; may sit within or cut across dimensions. | Stable identifier and versioned definition. |
| Subskill | More specific ability within a construct/dimension where useful and supported. | Stable identifier; taxonomy may be language/curriculum-specific. |
| Learning item | Unit of language/content that may be taught, practised or assessed. | Stable logical identity across revisions; not automatically a proficiency construct. |
| Activity | Learner-facing unit of work; may be instructional, practice or assessment-bearing. | Stable identity plus immutable released version. Completion alone is not evidence. |
| Assessment specification | Versioned declaration of target construct, mode, channel, conditions and scoring. | Stable identity and immutable version. |
| Attempt | One execution of an activity/assessment under recorded conditions. | Unique stable ID, learner, device/origin, versions, timestamps and status. Retries that restart are new attempts. |
| Evidence observation | Attributable observation of a response/performance, evaluated where applicable. | Unique stable ID; append-only source observation. Corrections are linked records. |
| Estimate | Derived inference for a defined construct/scope from eligible evidence and a named policy. | Rebuildable derived state; never a source observation. |
| Review state | Operational scheduling state for a reviewable target. | Separate from evidence/estimate; policy-versioned. Algorithm remains OQ-007. |
| Content version | Immutable version of a logical content/activity/assessment/rubric object. | Stable logical ID plus immutable version ID. |
| Content release | Immutable set of compatible content versions made available together. | Unique release ID, manifest, provenance and approval status. |
| Review/validation record | Auditable review of an exact content version/release under a named gate. | Unique ID, reviewer/role reference, decision, evidence and timestamp. Workflow remains OQ-008. |

## 3. Relationships

- A learner may use multiple device installations. Device identity never substitutes for learner identity.
- A learner studies within one or more directional language-pair configurations.
- Dimensions organize constructs; constructs may have subskills. Learning items map to constructs only through explicit curriculum/assessment rationale.
- An activity version may contain instruction, practice, assessment specifications or a combination.
- An attempt references one learner, one activity version, exact assessment/content versions where applicable, and its origin context.
- An attempt may contain multiple independently scored observations. Each observation references its attempt and relevant assessment version.
- An estimate derives from eligible observations under a named policy. No eligible observations means insufficient evidence, not low proficiency.
- Review state targets a defined reviewable entity and is not proficiency evidence.
- A release references immutable versions and their validation/approval records.

## 4. Identity contract

1. Every syncable source record MUST have a stable identifier across retries, export/import and device synchronization.
2. IDs MUST be globally unique within the system boundary or use a formally defined namespace. Encoding/generator are Open.
3. Learner identity MUST be distinct from device installation, login credentials, email and external provider subject.
4. Attempts, observations, correction/invalidation records, syncable review-state mutations, content versions, releases and review records MUST have stable identities when independently referenced or transferred.
5. A transport retry MUST reuse original source and idempotency identity; it MUST NOT create a second logical record.
6. IDs MUST NOT encode mutable personal information or proficiency semantics.
7. References MUST identify exact versions wherever historical interpretation depends on content, assessment, rubric or policy.
8. Merge, recovery, deletion, retention and pseudonymization are Open under OQ-014/OQ-016 and must be resolved before personal-data synchronization.

## 5. Source, derived and cached data

**Source records:** content definitions/provenance; attempts; response/evidence observations; correction/invalidation records; review/validation records; learner-authored source data.

**Derived state:** estimates, aggregates, materialized learner summaries and due-date projections. Each derivation identifies its inputs and policy version.

**Caches:** downloaded content/media, indexes and transient UI state. A cache is never the sole surviving copy of learner evidence or approval history.

Derived state and caches may be rebuilt/discarded only if the necessary source records and derivation rules remain available. Quota failure or cache eviction MUST NOT silently discard source evidence.

## 6. Ownership and lifecycle

- Learning domain owns meanings/invariants for learner, activity, assessment, attempt, evidence, estimate and review state.
- Content governance owns content version, release and validation records; roles/process remain OQ-008.
- Identity infrastructure maps authenticated principals to learner identities but does not define the learner entity.
- Local installations may create source records offline. Server authorization and sync behavior are governed separately by OQ-013.
- Historical attempts remain interpretable after content, rubric, scoring policy or taxonomy changes.

## 7. Explicitly open

ID encoding/generation; device reset/revocation; anonymous learner and account linking; shared-device session model; retention/erasure/export; exact taxonomy; storage schema/API/event envelope/PowerSync streams; scheduler semantics; statistical estimate representation; content authoring/release tooling.

## 8. Acceptance examples

- Two devices for one learner share learner identity but retain distinct installation identities.
- Retrying one offline attempt does not create duplicate logical records.
- A historical attempt retains the exact old activity/assessment/rubric version after correction.
- A due-date change does not create proficiency evidence.
- An estimate can be rebuilt without changing source observations.
- No eligible evidence is represented as insufficient, not zero ability.

## 9. Status

Architecture review is recorded in [V0-003A–D independent consistency review](v0-003-contract-consistency-review.md). Lucas approval is required before implementation or treating this as the approved domain contract. No schema, API, code or sync implementation is authorized.
