# Learning Model

Status: Draft. Describes interconnected learning systems as **requirements and relationships**, not an implementation. Evidence basis: [learning-methods](../research/learning-methods.md).

## Systems

| System | Responsibility | Depends on |
|---|---|---|
| **Learner model** | Holds evidence-based estimates of what the learner knows and can do, per dimension and knowledge type, with uncertainty | Assessment |
| **Instruction** | Explicit explanation of grammar, vocabulary, pronunciation and pragmatics, linked to examples | Curriculum, learner model |
| **Input** | Comprehensible reading and listening at appropriate difficulty; extensive reading and listening | Curriculum, learner model |
| **Production** | Speaking and writing tasks, including task-based activities | Instruction, input |
| **Pronunciation** | Perception and production training; intelligibility focus | Instruction, learner model |
| **Assessment and feedback** | Elicits evidence; gives corrective feedback; updates the learner model | All of the above |
| **Adaptive review** | Schedules retrieval practice of previously met items | Learner model |
| **Curriculum progression** | Chooses what to introduce next, from the learner model and curriculum structure | Learner model |

## Information flow

Learner activity (input, production, review) → assessment and feedback → learner model update → adaptive review and curriculum progression choose the next activities → instruction and input supply new material.

The learner model is the shared state. No system keeps a private copy of what the learner "knows".

## Why recognition, recall and application are assessed separately

Hypothesis H1 in [learning-methods](../research/learning-methods.md#t4--product-hypotheses-requiring-validation); the rationale is established.

| Knowledge type | Demand | Example |
|---|---|---|
| **Recognition** | Identify a form or meaning when shown | Choose the meaning of a word |
| **Recall** | Retrieve a form or meaning from memory without it being shown | Produce the word for a given meaning |
| **Contextual application** | Use the item correctly, in meaningful language, under communicative demand | Use the word in a sentence or conversation |

1. **They are different abilities.** Learners often recognize items they cannot produce (the receptive–productive distinction in vocabulary research; a source still needs to be added to [references](../research/references.md)). One score would overstate readiness.
2. **Retrieval practice is effortful retrieval.** Recall exercises engage the retrieval processes behind the testing effect more than recognition does (R2).
3. **Application involves more than the item.** Context, grammar, register and speed also matter. Success in isolated drills does not guarantee success in use (skill acquisition theory, R17).
4. **Scheduling differs by type.** Recognition decays and is restored differently from recall and application, so each needs its own review state.
5. **Diagnosis needs separation.** If a learner fails application but passes recall, the next activity should differ from the case where recall fails.

Requirement: the learner model records each item's status per knowledge type. Whether the model is per item, per feature or per skill is open ([OQ-006](../decisions/open-questions.md#oq-006)).

## Unresolved

Item granularity (word, collocation, construction, phoneme), the review algorithm ([OQ-007](../decisions/open-questions.md#oq-007)), and how evidence from different task types is combined.
