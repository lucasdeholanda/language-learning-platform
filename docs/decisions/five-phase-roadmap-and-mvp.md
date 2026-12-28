# LLP-DEC-021 — Five-Phase Roadmap and MVP Definition

**Decision ID:** LLP-DEC-021
**Status:** Approved design decision; phase exit criteria to be written
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-007; docs/product/roadmap.md

## Decision

Keep five product phases, with MVP deliverables distinguished from later phase outcomes and phase completion evidence-based. The MVP is one complete, representative A1 learning journey: multiple exercise types, deterministic feedback, pre-generated audio, progress persistence and synchronization. The AI tutor is deferred until the first tester feedback cycle identifies concrete educational problems it can solve. The AI tutor remains deferred until tester feedback identifies concrete educational problems it could solve; its consideration requires a separate evidence-based decision. Other post-MVP phases follow their own approved scope and exit criteria.

## Scope

Product roadmap structure and MVP definition.

## Rationale

GPT's roadmap review: strategy sound, original milestone order needs to change; the MVP should demonstrate the beta architecture rather than be a UI-only prototype.

## Alternatives and trade-offs

UI-only prototype without sync; merging curriculum and engine into one phase; an early constrained AI tutor.

## Consequences

The roadmap document is rewritten to five phases. GPT documentation work and Claude implementation may proceed in parallel under explicit rules.

## Affected V0 items

V0-001, V0-028.

## Superseded decisions

Replaces the six-phase (0–5) proposal in docs/product/roadmap.md. LLP-DEC-007 stays in force as the V0 scope exception.

## Remaining questions

Exact wording of V0 scope exception relative to the five phases; per-phase acceptance criteria.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
