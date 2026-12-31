# Roadmap

Status: **Approved five-phase structure; phase exit criteria remain to be specified.** Canonical decision: [LLP-DEC-021 — Five-Phase Roadmap and MVP Definition](../decisions/five-phase-roadmap-and-mvp.md). This document summarizes the approved structure and labels details not settled by that decision as proposals.

**Implementation authorization:** none is granted by this roadmap. Each implementation batch requires separate bounded approval and satisfied prerequisites.

## MVP — one complete A1 learning journey

The MVP is one complete, representative A1 learning journey, not a UI-only prototype and not completion of later product phases. Its approved outcome includes multiple exercise types, deterministic feedback, pre-generated audio, progress persistence and synchronization. The journey must demonstrate the intended product architecture; it is not evidence of learning effectiveness.

Content remains subject to the applicable independent review and rights gates. A1-01 remains experimental and unapproved for normal release until those gates pass.

## Five product phases

The five-phase structure is approved by DEC-021. The descriptions below preserve the prior roadmap's broad direction; exact phase exit criteria and sequencing details remain to be specified and must not be inferred as implementation commitments.

### Phase 1 — MVP and core learning journey

Deliver the one complete representative A1 journey described above. Demonstrate the core learning flow, deterministic feedback, audio, persistence and synchronization. Exit criteria must include end-to-end verification of the complete journey and required architecture behavior.

### Phase 2 — Curriculum breadth and validated content

Expand curriculum coverage beyond the single MVP journey. Content releases remain subject to schema, linguistic, pedagogical, assessment-validity and rights gates as applicable. A1-01 remains experimental until independent qualified review and rights clearance are complete.

### Phase 3 — Adaptive learning

Develop and validate adaptive progression and review scheduling under the approved learning/evidence contracts. The fixed 1/3/7/14/30-day scheduler is the approved initial policy; its failure/reset behavior remains open under DEC-032. Do not claim scientific optimality or demonstrated proficiency gains without appropriate validation.

### Phase 4 — AI tutor (deferred)

The AI tutor is deferred until the first tester-feedback cycle identifies concrete educational problems it could solve. Considering or implementing it requires a separate evidence-based decision. This feedback gate applies specifically to the AI tutor; it is not a blanket prerequisite for every later phase.

### Phase 5 — Expansion and effectiveness validation

Consider broader content, additional languages and formal evaluation of learning effectiveness. Expansion and efficacy claims require their own evidence, review and owner decisions. The language-agnostic goal is not proof that arbitrary languages are already supported.

## Cross-cutting requirements

Privacy, accessibility, offline support, synchronization, content governance and data integrity remain cross-cutting requirements.

- **Privacy:** OQ-014 is a hard gate before real personal learner data.
- **Accessibility and interface:** pt-BR interface, WCAG 2.2 AA, English learning content and on-demand Portuguese help are approved by DEC-026.
- **Offline/PWA:** one explicitly downloaded lesson must work offline; updates wait for learner confirmation; browser support is defined by DEC-025.
- **Synchronization and identity:** follow DEC-019 and the approved application-owned sync design. Do not revive the superseded PowerSync beta path.
- **Content:** independent qualified review and rights clearance remain mandatory for normal releases under DEC-016/028/029/031.

## Hosting and operational boundaries

R$0 is a development-only constraint. When external testers are onboarded, the approved topology is one small paid VPS with Fastify serving the PWA and connecting to PostgreSQL on the same origin. Deployment is manual; CI is deferred. See [DEC-022](../decisions/hosting-and-runtime-topology.md) and [DEC-035](../decisions/local-compose-and-ci-policy.md).

The local development Compose topology is PostgreSQL-only, with Fastify running on the host. PowerSync is historical/archived for this beta, not an active dependency.

## V0 scope exception

V0 is a deliberately scoped combination of selected foundations and capabilities. It is not completion of all five phases, a commitment to deliver every future capability, or evidence of learning effectiveness. See [LLP-DEC-007](../decisions/v0-roadmap-scope.md).

## Remaining roadmap work

- Define measurable exit criteria for each phase.
- Reconcile ticket-level dependencies and acceptance criteria with DEC-019 through DEC-035.
- Keep the AI tutor explicitly deferred pending tester feedback and a separate decision.
- Do not mark design, privacy, content-review or implementation gates complete merely because a roadmap phase is approved.
