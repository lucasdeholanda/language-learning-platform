# LLP-DEC-032 — Fixed Retrieval Scheduler

**Decision ID:** LLP-DEC-032
**Status:** Approved design decision; incorrect and non-independent response behavior not fully specified
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** V0-013; LLP-DEC-008

## Decision

The MVP uses a fixed review sequence of 1, 3, 7, 14 and 30 days. Only independent correct recall advances the sequence. The scheduling policy is versioned and deterministic. Adaptive scheduling (SM-2, FSRS) and personalization are deferred until longitudinal evidence and a designed comparison against this baseline exist.

## Scope

Spaced review in the MVP.

## Rationale

GPT's review: simple, reproducible, easy to evaluate; protects the distinction between assisted recognition and independent recall.

## Alternatives and trade-offs

SM-2; FSRS; arbitrary minimum review counts.

## Consequences

Scheduler evaluation is planned now and executed later.

## Affected V0 items

V0-013.

## Superseded decisions

None.

## Remaining questions

Behavior for incorrect, assisted and abandoned responses is **not** decided here. GPT's review proposed that incorrect retrieval reset the sequence and that abandonment not count as failure; those remain proposals until approved.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
