# Architecture and Governance Approvals
Work item: LLP-ARCH-020 — Record Lucas's approvals following LLP-ARCH-013–019

Decision ID: LLP-DEC-014
Status: Approved — bounded to the decisions below
Date: 22/12/2026
Approver: Lucas
Related: LLP-DEC-009, LLP-DEC-011, LLP-DEC-012, LLP-DEC-013; LLP-ARCH-016–019; V0-004, V0-005, V0-006, V0-011A; LLP-POWERSYNC-ACCEPT-001

## Decisions

Lucas explicitly approved the following recommendations on 22/12/2026:

1. **V0-004 — Evidence quality, independence and correction contract.** Approved as the canonical policy baseline for validity, evidence quality, independence, eligibility and append-only correction/supersession. The contract does not choose numeric quality scores, statistical independence formulas, database/API schemas or UX. Implementation remains separately gated.
2. **V0-011A — Dimension and assessment applicability contract.** Approved with the current capability limits. Writing, speaking, fluency and pronunciation production are not currently supportable in V0; pronunciation perception may be partially supportable. These are current capability limits, not permanent product exclusions. No recording, ASR, data collection or implementation is authorized by this decision.
3. **V0-005 — Content quality and approval workflow.** Approved as a governance baseline only. It is not operational until qualified reviewers and availability, rights clearance, and release authority are confirmed. No content is thereby approved for release.
4. **V0-006 — Initial package manager.** npm workspaces are approved as the initial package manager. This resolves the package-manager choice for design and future implementation planning; it does not authorize workspace creation, manifests, lockfiles, dependency installation or local checkout changes.
5. **PowerSync browser/device matrix.** Approved as the evaluation test target in LLP-POWERSYNC-ACCEPT-001, not as a final browser/device support promise. Final support claims depend on observed evaluation results and a subsequent decision where required.

## Explicit exclusions and unapproved gates

This decision does not approve:
- merging design/v0-plan-revision-2 into main;
- creating or updating a pull request;
- CI, GitHub Actions or automated sweeps;
- adding a LICENSE file or choosing a repository license;
- local execution of LLP-POWERSYNC-LOCAL-001 (Phase B OPFS persistence);
- local execution of LLP-POWERSYNC-LOCAL-002 (Phase C local self-hosted synchronization);
- local software installation, dependency installation, machine configuration changes, local services, databases, containers or browser automation;
- application/workspace implementation, deployment, hosting, cloud resources or production/real learner-data use.

The two PowerSync local execution tasks each require separate, explicit Lucas approval. Approval of the evaluation plan and browser matrix does not imply approval of either task. Phase C remains independently gated even if Phase B is approved.

## Consequences

- V0-004 and V0-011A are approved architecture contracts and may be treated as normative inputs by dependent design work.
- V0-005 is an approved governance baseline but cannot be treated as operational until its people, rights and release-authority prerequisites are met. V0-007 content release remains blocked by those prerequisites.
- V0-006 uses npm workspaces as its selected initial package manager; implementation remains separately gated.
- The PowerSync browser matrix is the required evaluation target, but no browser class is yet promised as supported.
- LLP-DEC-012 and LLP-DEC-013 remain unchanged; this decision supplements rather than replaces them.
- OQ-013, OQ-014, OQ-016, OQ-018, hosting and repository governance remain open where not explicitly resolved above.

## Approval record

This record captures Lucas's explicit approvals relayed by Claude on 22/12/2026. No PR, merge, CI, LICENSE, local installation or PowerSync local execution was approved.
