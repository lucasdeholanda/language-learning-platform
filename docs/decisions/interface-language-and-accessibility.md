# LLP-DEC-026 — Interface Language and Accessibility

**Decision ID:** LLP-DEC-026
**Status:** Approved design decision; screens and coverage reporting to be specified
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-010; V0-020; V0-021

## Decision

The beta interface is pt-BR; learning content is English from the start. Portuguese explanations are available on demand, never mandatory and never removed automatically. The engineering target is WCAG 2.2 AA, with manual keyboard and screen-reader testing as a release gate. Language identity and coverage are properties of published learning content, not presentation assumptions.

## Scope

Interface language, native-language assistance and accessibility target.

## Rationale

GPT's review: English must be understandable from the first interaction without forcing beginners to leave Portuguese; a formal target avoids retrofitting.

## Alternatives and trade-offs

Fully multilingual interface; English-only interface; permanently visible translations; automatic adaptive hiding; an informal checklist.

## Consequences

Roughly four screens in the MVP; no assistance-fading algorithm (that remains a beta validation question).

## Affected V0 items

V0-020, V0-021.

## Superseded decisions

None.

## Remaining questions

Assistance-fading policy; accessibility test plan.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
