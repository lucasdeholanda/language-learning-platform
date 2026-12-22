# Roadmap

Status: **Proposal** (revised after Architectural Review 01; proposed by the architect, not yet approved by Lucas). Approved scope decisions are recorded separately and remain binding; see [V0 roadmap scope decision LLP-DEC-007](../decisions/v0-roadmap-scope.md).

**Approved implementation commitments: none.** The phases below are a proposed sequence, not commitments. Scope, order and timing are for the architect and Lucas to decide, and nothing here authorizes application implementation. No dates are given.

## Phase 0 — Research and architectural foundations

Establish the pedagogical and evidence base and the architectural decisions needed before building: learning model, proficiency framework, assessment principles, language-specific requirements, evidence classification, and the immediate foundational decisions in [open-questions](../decisions/open-questions.md).

Exit signal (proposal): foundational decisions recorded as approved in `docs/decisions/`, and a plan for the core engine approved by the architect and Lucas.

## Phase 1 — Core learning engine

The language-agnostic engine: learner model, evidence handling, content delivery, spaced retrieval and assessment modes ([learning-model](../pedagogy/learning-model.md), [proficiency-framework](../pedagogy/proficiency-framework.md)). Must not depend on an LLM ([ai-integration-principles](../architecture/ai-integration-principles.md)). Technology is not selected ([OQ-002](../decisions/open-questions.md#oq-002)).

## Phase 2 — Validated A1–A2 curriculum

Structured beginner content for both language directions with provenance, versioning and validation status, including expert review ([curriculum-design](../pedagogy/curriculum-design.md)).

## Phase 3 — Adaptive learning

Learner model driving review scheduling and progression, placement, and separate evidence by assessment mode. Our scheduling implementation is an E4 hypothesis and needs evaluation ([learning-methods](../research/learning-methods.md#e4--product-hypotheses-requiring-validation)).

## Phase 4 — AI tutor

Conversational practice and feedback under the controls in [ai-integration-principles](../architecture/ai-integration-principles.md). Classified E3 ([learning-methods](../research/learning-methods.md#e3--promising-evidence-with-implementation-limitations)); needs evaluation before release.

## Phase 5 — Expansion and effectiveness validation

Content beyond A2, additional languages (validating [language-agnostic-design](../architecture/language-agnostic-design.md)), and studies of whether the product improves proficiency ([OQ-017](../decisions/open-questions.md#oq-017)).

## Cross-cutting requirements

Privacy, accessibility, offline support and synchronization are architectural requirements on every phase, not deferred standalone features ([requirements](requirements.md), [architecture-overview](../architecture/architecture-overview.md)). The local-first/backend-synchronization direction is approved by [LLP-DEC-003](../decisions/local-first-synchronization.md); detailed synchronization, privacy and accessibility designs remain open ([OQ-013](../decisions/open-questions.md#oq-013), [OQ-014](../decisions/open-questions.md#oq-014), [OQ-018](../decisions/open-questions.md#oq-018)).

## V0 scope exception

V0 is a deliberately scoped combination of selected foundations and capabilities from multiple roadmap phases. It is not completion of those phases, a commitment to deliver every proposed capability, or evidence of learning effectiveness. The canonical scope decision is [LLP-DEC-007 — V0 Roadmap Scope Exception](../decisions/v0-roadmap-scope.md).

## Change from the first draft

The first draft's Phase 1 (learning foundations) is now Phase 0; a Phase 1 core learning engine was added; the later phases were renumbered; Phase 2 now says "validated" and Phase 5 includes effectiveness validation.
