# LLP-DEC-033 — Minimal Language Capability Boundary

**Decision ID:** LLP-DEC-033
**Status:** Approved design decision; interface not designed
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** V0-010; V0-014

## Decision

Language-specific behavior sits behind a minimal explicit boundary with one implementation, and statically declared capabilities with explicit supported/unsupported states. Avoid a general plugin or dynamic language-service framework. Single-language contract tests now; full cross-implementation conformance is required when a second language implementation is introduced.

## Scope

Language abstraction for the beta.

## Rationale

GPT's review: preserves future flexibility without paying for hypothetical complexity.

## Alternatives and trade-offs

Full provider interface; runtime capability negotiation; no boundary until Portuguese is implemented.

## Consequences

V0-010 narrows; V0-014 replaces the generalized capability architecture.

## Affected V0 items

V0-010, V0-014.

## Superseded decisions

None.

## Remaining questions

Documentation changes to language-agnostic-design.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
