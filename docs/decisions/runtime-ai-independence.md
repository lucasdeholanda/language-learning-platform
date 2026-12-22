# Runtime AI Independence for Core Learning

Decision ID: LLP-DEC-005
Status: Approved
Date: 22/12/2026
Resolves: D-03; narrows the V0 runtime boundary under OQ-010

## Decision

Core learning must not require runtime LLM or cloud-AI services. The following capabilities must remain functional without runtime AI availability: core learning activities, assessment, evidence generation and preservation, proficiency estimation, and review scheduling.

Optional AI-assisted features may be considered separately. Their providers, models, data flows, cost limits, privacy controls, fallback behavior and product scope remain undecided and require separate approval. The absence, outage or removal of an optional AI feature must not block the core learning loop.

AI-assisted content authoring is distinct from runtime AI. Any generated or AI-assisted content remains subject to the approved schema, linguistic, pedagogical, assessment-validity, provenance and licensing gates before release.

## Boundaries

This decision does not prohibit all future AI use. It does not select or reject a provider, model, local inference runtime, authoring tool, or optional user-facing AI capability. OQ-010 remains open for those details.

## Consequences

- Core domain and application contracts must not require an LLM/cloud-AI call to complete their required behavior.
- Optional AI integrations must be isolated behind replaceable boundaries and must fail without blocking core learning.
- Tests must demonstrate core learning behavior with runtime AI unavailable.
- Content approval gates apply regardless of whether content was authored manually or with AI assistance.

## Alternatives considered

- Make core learning dependent on runtime AI: rejected because availability, cost, privacy and provider changes would threaten the essential learning loop.
- Prohibit all AI use: not selected; optional and authoring use remains open under separate controls.

## Approval

Approved by Lucas on 22/12/2026. No runtime AI provider or optional feature is authorized by this decision.