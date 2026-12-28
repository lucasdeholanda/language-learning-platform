# LLP-DEC-029 — Content Provenance and Asset Rights

**Decision ID:** LLP-DEC-029
**Status:** Approved design decision; procedure to be written
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-016; V0-015; OQ-009

## Decision

Track every externally sourced asset individually; record original content at the content-item level with minimal authorship metadata. Permitted bases for use: original work, explicit permission, CC0 or CC BY, each with documented attribution and modification permissions. Rights checks are manual for the beta; automation only after a demonstrated operational problem. Provenance records attach to immutable content releases.

## Scope

Provenance and usage rights of beta content.

## Rationale

GPT's review: proportionate, auditable provenance without a rights-management subsystem.

## Alternatives and trade-offs

Per-sentence tracking; accepting any license after manual review; banning all third-party material; automated license validation.

## Consequences

Revised V0-015 scope; no dependency on sync, PWA or hosting.

## Affected V0 items

V0-015, V0-005, V0-007.

## Superseded decisions

None.

## Remaining questions

Per-source clearance remains open (OQ-009); no source is blanket-cleared.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
