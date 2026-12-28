# LLP-DEC-034 — Minimal Append-only Evidence and Proficiency Reporting

**Decision ID:** LLP-DEC-034
**Status:** Approved design decision; minimum evidence criteria per dimension open
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-008; LLP-DEC-012; V0-003..V0-011A

## Decision

Evidence is minimal and append-only: explicit eligibility rules, correction references and versioned derivation policies; history is never silently erased. Independence rules are specific to assessment type. The beta reports demonstrated proficiency by dimension using three qualitative states: Limited, Moderate and Strong. Evidence strength remains distinct from proficiency and must not be represented by, or conflated with, those proficiency labels. Untested dimensions remain distinguishable from dimensions where evidence demonstrates Limited proficiency. No numeric proficiency score or learner-facing overall CEFR classification is reported. CEFR references may label content objectives. Untested dimensions stay distinguishable from weak ones; assisted and independent performance are not conflated.

## Scope

Evidence storage and learner-facing proficiency reporting.

## Rationale

GPT's evidence and proficiency reviews: defensible feedback over impressive dashboards.

## Alternatives and trade-offs

Full evidence-quality framework; numeric scores and confidence; universal independence scoring; overall CEFR estimate.

## Consequences

Less analytical flexibility initially; proficiency states must be kept distinct from evidence strength.

## Affected V0 items

V0-003A–D, V0-004, V0-009, V0-011A/011/012, V0-023, V0-024.

## Superseded decisions

None.

## Remaining questions

Minimum evidence criteria per dimension; which dimensions are assessable in the first content release.

## Implementation status

Not implemented. Sync conflict policy note: last-write-wins applies to learner preferences only, never to append-only evidence; "newest" means server commit order, not client timestamps.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
