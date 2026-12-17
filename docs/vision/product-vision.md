# Product Vision

Status: Draft for architect review.

## Product

A language-learning application grounded in second-language-acquisition research. It teaches vocabulary, grammar, reading, listening, writing, speaking and pronunciation, and it measures real proficiency in each.

## Initial language directions

- en-US → pt-BR (American English speakers learning Brazilian Portuguese)
- pt-BR → en-US (Brazilian Portuguese speakers learning American English)

Language-specific needs: [language-specific-requirements](../pedagogy/language-specific-requirements.md).

## Long-term objectives

1. Measure proficiency per skill, not completion or streaks ([proficiency-framework](../pedagogy/proficiency-framework.md)).
2. Support additional languages without rewriting the learning engine ([language-agnostic-design](../architecture/language-agnostic-design.md)).
3. Combine spaced retrieval, contextual vocabulary, explicit grammar, comprehensible input, speaking and writing practice, corrective feedback, pronunciation training and task-based learning ([learning-model](../pedagogy/learning-model.md)).
4. Personalize progression from assessed ability.
5. Work offline ([offline-first-requirements](../architecture/offline-first-requirements.md)).
6. Use AI where it helps, without letting AI output become trusted curriculum unreviewed ([ai-integration-principles](../architecture/ai-integration-principles.md)).

## Non-goals (current)

- Engagement optimization as a primary objective (streaks, points) at the expense of learning.
- Treating CEFR levels as the platform's internal model ([why](../pedagogy/proficiency-framework.md)).
- Any implementation work before architectural approval.

Principles: [product-principles](product-principles.md). Learners: [target-learners](target-learners.md). Phases: [roadmap](../product/roadmap.md).
