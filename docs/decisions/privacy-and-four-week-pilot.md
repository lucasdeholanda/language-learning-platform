# LLP-DEC-023 — Privacy Gate and Four-Week Pilot

**Decision ID:** LLP-DEC-023
**Status:** Approved design decision; privacy/legal inputs open
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** OQ-014; V0-026; V0-027; LLP-DEC-002

## Decision

OQ-014 gates real learner data. Real learner data (ordinary progress, preferences, necessary account information; no sensitive personal data, no minors, no unnecessary free-text) is admitted only after the privacy and deletion safeguards operate. Lucas handles access, export and deletion requests manually and keeps a small request log. The legal identity of the controller is documented, not assumed. The pilot runs for four weeks under control; expansion needs a separate decision with: no unresolved critical privacy or security issue, working export and deletion, no unexplained synchronization data loss, evidence that testers use the product independently, evidence of repeated learning activity, and Lucas's explicit approval.

## Scope

Privacy gate and pilot expansion criteria.

## Rationale

GPT's privacy/pilot review: restricted real data is the best balance for 1–3 testers; a privacy dashboard is premature.

## Alternatives and trade-offs

Synthetic data only; full real-data pilot; dedicated privacy tooling; expansion based on test results alone.

## Consequences

The beta stays synthetic-only until OQ-014 is closed.

## Affected V0 items

V0-026, V0-027.

## Superseded decisions

None.

## Remaining questions

OQ-014 legal and privacy requirements (including applicable Brazilian rules); retention periods; participation and withdrawal wording.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
