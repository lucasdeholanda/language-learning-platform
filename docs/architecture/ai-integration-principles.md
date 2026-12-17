# AI Integration Principles

Status: Draft. Principles and requirements, not provider or model choices ([OQ-010](../decisions/open-questions.md#oq-010)).

## Principles

1. **Replaceable provider.** The platform depends on capabilities (for example text generation, speech recognition, speech synthesis), not on one vendor. Replacing a provider must not change learner data or curriculum.
2. **AI output is untrusted by default.** AI-generated educational content (explanations, examples, exercises, texts, audio) does not become trusted curriculum automatically. It needs recorded human review or an approved validation process before entering the curriculum ([curriculum-design](../pedagogy/curriculum-design.md)).
3. **Provenance.** Every content item records whether it was human-authored, AI-assisted or AI-generated, and its review status.
4. **Separate generation from trust.** Generated material enters a draft or candidate state. Promotion to curriculum is an explicit act.
5. **Real-time AI output is not curriculum.** Tutor responses in a live session may be shown to the learner, but must be labelled and must not be silently added to curriculum or to assessment banks.
6. **Assessment safeguards.** AI scoring or feedback used for proficiency estimates requires measured agreement with expert judgment ([assessment-and-evidence](../research/assessment-and-evidence.md)).
7. **Language quality is checked.** Quality for Brazilian Portuguese and American English, including register and dialect, cannot be assumed ([OQ-011](../decisions/open-questions.md#oq-011)).
8. **Privacy.** Learner data sent to third parties must be minimized and governed by a policy not yet defined ([OQ-014](../decisions/open-questions.md#oq-014)).
9. **No LLM dependence for core learning.** Core learning functionality (curriculum delivery, review, assessment of closed-form items, progress reporting) must not depend on an LLM. Core study must also work when AI services are unavailable ([offline-first-requirements](offline-first-requirements.md)). LLM features augment the core and may be absent.
10. **Reproducibility.** Record which model/provider and prompt version produced stored content, so it can be audited or regenerated.

## Open

Provider selection, evaluation method, cost limits, on-device vs hosted inference, and safety handling for open-ended conversation.
