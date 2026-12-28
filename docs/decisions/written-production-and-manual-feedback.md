# LLP-DEC-027 — Written Production and Manual Feedback

**Decision ID:** LLP-DEC-027
**Status:** Approved design decision; rubric specification pending
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-016; V0-019; V0-022

## Decision

The beta includes short written submissions with manual feedback from a reviewer; speaking is deferred. Assessment uses three qualitative rubric dimensions, with no numeric grades, automated scoring or learner-facing CEFR proficiency claims. Submissions are immutable; reviews are recorded separately; the lifecycle has two states (submitted, reviewed) with optional later attempts.

## Scope

Productive-skill practice in the beta.

## Rationale

GPT's review: gives real written practice and human feedback without audio infrastructure or an assessment platform.

## Alternatives and trade-offs

Include speaking; numeric or CEFR-graded rubric; a full review workflow engine.

## Consequences

Narrows V0-019 and V0-022; reuses existing attempt and evidence contracts.

## Affected V0 items

V0-003, V0-004, V0-019, V0-022.

## Superseded decisions

None.

## Remaining questions

The names and descriptors of the three rubric dimensions are not decided here; they belong to the rubric specification and its review.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
