# Demo/V0 Technology Selection Boundary

Decision ID: LLP-DEC-004
Status: Approved
Date: 22/12/2026
Resolves: D-02; updates OQ-002

## Decision

Do not build a disposable proof-of-concept stack that is expected to be replaced before the intended demo/V0. Evaluate candidate technologies against the approved product requirements and select a stack intended to serve as the foundation for the demo/V0 and subsequent product evolution.

The evaluation must consider the complete relevant system boundary, including client/runtime, UI, local persistence, backend/API, identity integration approach, synchronization, testing, deployment, observability and maintainability. It must explicitly account for local-first operation with backend synchronization, offline study, evidence integrity, privacy, accessibility and the project's language-learning domain requirements.

## Boundaries

This decision does not select any particular language, framework, database, hosting provider, identity provider, vendor or library. It does not require every long-term operational detail to be settled before a bounded demo/V0 evaluation. Candidates and tradeoffs must be documented, and Lucas must approve the resulting stack selection.

OQ-002 is no longer a question of whether to choose a throwaway POC stack. It remains open for the actual technology evaluation and explicit approval of the demo/V0 foundation. Future changes remain possible when supported by evidence and a recorded decision.

## Consequences

- V0-002 must evaluate and propose the intended demo/V0 product foundation, not a disposable stack.
- Technology-dependent tickets remain blocked until the evaluation and stack approval are complete.
- The architecture should avoid unnecessary premature commitment to long-term hosting/operations where those details do not affect the demo/V0 decision.

## Alternatives considered

- Disposable POC stack: rejected because it creates avoidable replacement work and risks validating an architecture that cannot become the product foundation.
- Decide every long-term production/operations detail immediately: rejected as unnecessary scope expansion.

## Approval

Approved by Lucas on 22/12/2026. The technology selection itself remains pending.