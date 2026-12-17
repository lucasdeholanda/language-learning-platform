# Language-Agnostic Design

Status: Draft. Requirements only; representation is the architect's decision.

## Requirement

Adding a language or language pair must not require rewriting the learning engine. The engine handles generic concepts (items, evidence, knowledge types, schedules, tasks). Languages supply data.

## Separation

| Belongs to the engine | Belongs to language configuration/content |
|---|---|
| Learner model mechanics, review scheduling, progression logic | Vocabulary, grammar inventory, phonology, orthography |
| Assessment evidence handling | Assessment items and rubrics for the language |
| Content delivery and sequencing | Curriculum, texts, audio |
| Feedback pipeline | Error taxonomies and contrastive notes per language pair |

Full list of what a language must supply: [language-specific-requirements](../pedagogy/language-specific-requirements.md#extension-model-requirement).

## Constraints

- No hard-coded language codes or grammar rules in engine logic.
- Writing systems, text direction and tokenization differ across languages. The first two languages are alphabetic, left-to-right Latin script, so this requirement is untested until a third language is considered.
- Language *pairs* matter: interference depends on native and target language.
- UI language and learning language are separate concerns ([OQ-018](../decisions/open-questions.md#oq-018)).

## Validation (proposal)

Before declaring the design language-agnostic, review it against at least one language that differs substantially from en-US and pt-BR. Which one is open.
