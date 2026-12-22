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

OQ-002 is resolved by the explicit selection in [LLP-DEC-011](technology-foundation.md). The PowerSync acceptance evaluation remains a mandatory pre-implementation gate. Future changes remain possible when supported by evidence and a recorded decision.

## Consequences

- V0-002 must evaluate and propose the intended demo/V0 product foundation, not a disposable stack.
- The selected stack is recorded in LLP-DEC-011; the PowerSync evaluation gate remains open until its acceptance criteria pass.
- V0-002B architecture boundaries were approved under LLP-DEC-012, unlocking V0-006 design only. Sync implementation remains blocked by the mandatory PowerSync acceptance gate and OQ-013/OQ-014; other implementation remains subject to its ticket prerequisites and separate Lucas authorization.
- The architecture should avoid unnecessary premature commitment to long-term hosting/operations where those details do not affect the demo/V0 decision.

## Alternatives considered

- Disposable POC stack: rejected because it creates avoidable replacement work and risks validating an architecture that cannot become the product foundation.
- Decide every long-term production/operations detail immediately: rejected as unnecessary scope expansion.

## Approval

The evaluation approach was approved by Lucas on 22/12/2026. The actual technology foundation was explicitly approved by Lucas on 22/12/2026 and is recorded in LLP-DEC-011.
