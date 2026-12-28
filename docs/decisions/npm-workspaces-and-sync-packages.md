# LLP-DEC-024 — npm Workspaces and Sync Packages

**Decision ID:** LLP-DEC-024
**Status:** Approved design decision; review of existing code pending
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-014; V0-006; V0-002B

## Decision

One repository using npm workspaces, with separate `apps/` and `packages/`. Distinct `sync-protocol` and `sync-client` packages; `sync-api` stays independent; client packages import no server implementation; a future PWA is an independent application. Packages are created incrementally. The existing untracked implementation is preserved, reviewed in a bounded architectural review, corrected, and only then staged and committed.

## Scope

Repository and package structure.

## Rationale

GPT's workspace review: change, do not rebuild; discarding tested work would add regression risk.

## Alternatives and trade-offs

No workspaces initially; one combined protocol-and-client package; discard and rebuild.

## Consequences

The current `apps/sync-api` (which contains its own client library) must be reviewed against this structure before any commit.

## Affected V0 items

V0-006, V0-002B.

## Superseded decisions

None.

## Remaining questions

Whether the current implementation already respects the separation; the separate review task.

## Implementation status

Not implemented. Existing code is untracked and uncommitted.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
