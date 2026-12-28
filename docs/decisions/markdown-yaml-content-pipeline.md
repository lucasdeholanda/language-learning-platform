# LLP-DEC-031 — Markdown/YAML Content Pipeline

**Decision ID:** LLP-DEC-031
**Status:** Approved design decision; pipeline not built
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-016; V0-005; V0-007

## Decision

Content is authored as Markdown with YAML frontmatter, with structured assessment data where necessary. Each release is one immutable content package with a hashed manifest, its content, referenced assets and source provenance. Independent qualified review remains mandatory for normal releases under LLP-DEC-016; if no reviewer is available, normal release waits. A learner must always be traceable to the exact content version.

## Scope

Authoring format and release artifact.

## Rationale

GPT's review: best balance of readability and structure, with stronger operational guarantees than Git-only releases.

## Alternatives and trade-offs

Pure YAML/JSON; separate JSON/YAML files everywhere; Git commit only; database-only snapshots; Lucas self-approving normal releases (rejected).

## Consequences

CMS, workflow automation, signed attestations and hosted publishing are deferred.

## Affected V0 items

V0-005, V0-007.

## Superseded decisions

None.

## Remaining questions

Reviewer identification; release dispute procedure.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
