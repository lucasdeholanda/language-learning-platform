# Domain Contracts and Architecture Boundaries
Work item: LLP-ARCH-013 — Record Lucas's approval of V0-003A–D and V0-002B

Decision ID: LLP-DEC-012
Status: Approved
Date: 22/12/2026
Approver: Lucas
Resolves: V0-003A, V0-003B, V0-003C, V0-003D, V0-002B approval gates
Related: LLP-DEC-001, LLP-DEC-003, LLP-DEC-008, LLP-DEC-009, LLP-DEC-011; LLP-ARCH-012; V0-003A–D; V0-002B; V0-006

## Decision

Lucas explicitly approved all three proposals submitted after LLP-ARCH-012:

1. **V0-003A–D are approved as the canonical domain, assessment/evidence, proficiency/uncertainty/aggregation, and content-versioning/release contracts.** Their current documents are canonical. Changes to normative semantics require a new explicit owner decision and an auditable update.
2. **V0-002B architecture and package boundaries are approved.** Logical component responsibilities, dependency direction, prohibited imports, persistence/sync boundary and testing boundaries are binding architecture constraints.
3. **V0-006 design work is unlocked.** It may specify workspace/package layout, boundary enforcement, developer workflow and reproducible commands. It does not authorize creation of a workspace, packages, manifests, lockfiles, source code or tests. Implementation remains separately gated.

## Conditions retained as hard dependencies

LLP-ARCH-012 returned PASS WITH CONDITIONS. Lucas approved the contracts with its four significant findings retained as hard dependencies, not waived:

- **S-01 — Identity lifecycle:** OQ-013, OQ-014 and OQ-016 remain hard gates for real learner identity, account lifecycle, privacy and personal-data synchronization. Stable device/record identity and reconciliation must be specified before sync implementation.
- **S-02 — Evidence eligibility:** V0-004 and V0-011A remain hard prerequisites before estimate/evidence-eligibility implementation. No implementation may assume all scored responses are eligible or propagate evidence across constructs without approved applicability.
- **S-03 — Content governance:** V0-005, OQ-008, OQ-009 and OQ-011 remain hard prerequisites for governed content release. Technical validity cannot substitute for linguistic, pedagogical, assessment-validity or rights review.
- **S-04 — PowerSync semantics:** OQ-013 and OQ-014, plus the mandatory PowerSync acceptance gate in LLP-DEC-011, remain prerequisites before sync implementation or personal learner-data synchronization. Replication is not authorization, evidence validation or domain conflict policy.

Minor findings M-01–M-04 remain design follow-ups in dependent tickets; approval does not waive them.

## Consequences

- V0-003A–D are approved contracts, not proposals.
- V0-002B is the approved architecture-boundary baseline.
- V0-006 design may proceed; no code/workspace changes are authorized.
- V0-004, V0-005, V0-007, V0-011A and detailed OQ-013/OQ-014/OQ-016 work remain prerequisites where identified.
- UX, visual design, learner-facing interaction and accessibility presentation remain Lucas-approved decisions.
- Hosting, OQ-013, OQ-014 and OQ-016 remain owner gates.

## Explicit exclusions

This decision does not authorize application implementation, workspace/package creation, dependency installation, local checkout changes, local service execution, CI, GitHub Actions, PR, merge, deployment, cloud resources, hosting, production accounts or real learner-data collection/synchronization. It does not select a package manager, ORM, identity provider, hosting provider, region, UI component library or CI system.

## Approval record

Lucas's explicit instruction on 22/12/2026: “Approve all three.” This record captures approval of V0-003A–D and V0-002B, and authorization to proceed with V0-006 design only.