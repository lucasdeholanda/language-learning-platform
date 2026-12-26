# Language Learning Platform

An evidence-based, adaptive and language-agnostic language-learning platform, with a proposed RPG product track built on the shared learning foundation.

**Status:** Documentation foundation only. No application code exists. Architecture, technology and roadmap are proposals pending architect review (see [open questions](docs/decisions/open-questions.md)).

## Goal

Teach second languages using established second-language-acquisition (SLA) research, and measure actual proficiency rather than exercise completion or streaks.

The repository also explores a game-based product in which the target language is the operating language of the world and language learning is integrated into exploration, puzzles, combat, dialogue and progression. See [Language-Learning RPG](docs/game/README.md).

Initial language directions:

| Direction | Code |
|---|---|
| American English → Brazilian Portuguese | en-US → pt-BR |
| Brazilian Portuguese → American English | pt-BR → en-US |

The long-term aim is a language-agnostic engine: new languages should be added as configuration and content, not by rewriting the learning engine.

## Reading order for agents and contributors

1. [AGENTS.md](AGENTS.md) — operating rules (read first).
2. [Product vision](docs/vision/product-vision.md)
3. [Learning model](docs/pedagogy/learning-model.md) and [proficiency framework](docs/pedagogy/proficiency-framework.md)
4. [Architecture overview](docs/architecture/architecture-overview.md)
5. [Game product track](docs/game/README.md) — read for the RPG concept and its open decisions.
6. [Open questions](docs/decisions/open-questions.md) — everything not yet decided.

## Documentation map

| Area | Documents |
|---|---|
| Vision | [product-vision](docs/vision/product-vision.md), [product-principles](docs/vision/product-principles.md), [target-learners](docs/vision/target-learners.md) |
| Research | [research-overview](docs/research/research-overview.md), [learning-methods](docs/research/learning-methods.md), [assessment-and-evidence](docs/research/assessment-and-evidence.md), [references](docs/research/references.md) |
| Pedagogy | [learning-model](docs/pedagogy/learning-model.md), [proficiency-framework](docs/pedagogy/proficiency-framework.md), [curriculum-design](docs/pedagogy/curriculum-design.md), [language-specific-requirements](docs/pedagogy/language-specific-requirements.md) |
| Architecture | [architecture-overview](docs/architecture/architecture-overview.md), [language-agnostic-design](docs/architecture/language-agnostic-design.md), [ai-integration-principles](docs/architecture/ai-integration-principles.md), [offline-first-requirements](docs/architecture/offline-first-requirements.md) |
| Product | [requirements](docs/product/requirements.md), [user-experience](docs/product/user-experience.md), [roadmap](docs/product/roadmap.md) |
| Game | [game vision](docs/game/game-vision.md), [gameplay loop](docs/game/gameplay-loop.md), [language mechanics](docs/game/language-mechanics.md), [combat design](docs/game/combat-design.md), [proficiency and progression](docs/game/proficiency-and-progression.md), [vertical slice](docs/game/vertical-slice.md), [research and validation](docs/game/research-and-validation.md), [open questions](docs/game/open-questions.md), [game roadmap](docs/game/roadmap.md) |
| Decisions | [open-questions](docs/decisions/open-questions.md) |

## Conventions

- Each fact has one canonical home; other documents link to it instead of repeating it.
- Documents are labelled **Requirement** (needed, technology-neutral), **Proposal** (suggested, not approved) or **Open** (undecided).
- No technology choice is final unless recorded as approved in `docs/decisions/`.

## License

Not yet chosen (deferred). See [OQ-001](docs/decisions/open-questions.md#oq-001).
