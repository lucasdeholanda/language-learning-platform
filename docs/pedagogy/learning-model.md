# Learning Model

Status: Draft, revised after Architectural Review 01 (proposed). Describes interconnected learning systems as **requirements and relationships**, not an implementation. Evidence basis: [learning-methods](../research/learning-methods.md).

## Systems

| System | Responsibility | Depends on |
|---|---|---|
| **Learner model** | Shared evidence-based representation of observed performance and estimated ability, organized by dimension, construct, subskill and assessment mode, with uncertainty and traceability | Assessment |
| **Instruction** | Explicit explanation of grammar, vocabulary, pronunciation and pragmatics, linked to examples | Curriculum, learner model |
| **Input** | Comprehensible reading and listening at appropriate difficulty; extensive reading and listening | Curriculum, learner model |
| **Production** | Speaking and writing tasks, including task-based activities | Instruction, input |
| **Pronunciation** | Perception and production training; intelligibility focus | Instruction, learner model |
| **Assessment and feedback** | Elicits evidence; gives corrective feedback; updates the learner model | All of the above |
| **Adaptive review** | Schedules retrieval practice of previously met items | Learner model |
| **Curriculum progression** | Chooses what to introduce next, from the learner model and curriculum structure | Learner model |

## Information flow

Learner activity (input, production, review) → assessment and feedback → learner model update → adaptive review and curriculum progression choose the next activities → instruction and input supply new material.

The learner model is the shared state. No system keeps a private copy of what the learner "knows". Its requirements are in [proficiency-framework](proficiency-framework.md).

## Why recognition, recall and application are assessed separately

Hypothesis H1 in [learning-methods](../research/learning-methods.md#e4--product-hypotheses-requiring-validation); the rationale is established, our implementation is not.

| Assessment mode | Demand | Example |
|---|---|---|
| **Recognition** | Identify a form or meaning when shown | Choose the meaning of a word |
| **Recall** | Retrieve a form or meaning from memory without it being shown | Produce the word for a given meaning |
| **Contextual application** | Use the item correctly, in meaningful language, under communicative demand | Use the word in a sentence or conversation |

These are **assessment modes, not sequential learner states.** A learner can be assessed in any mode at any time, and need not pass recognition before recall or application.

1. **They are different abilities.** Learners often recognize items they cannot produce (the receptive–productive distinction in vocabulary research; a source still needs to be added to [references](../research/references.md)). One score would overstate readiness.
2. **Retrieval practice is effortful retrieval.** Recall exercises engage the retrieval processes behind the testing effect more than recognition does (R2).
3. **Application involves more than the item.** Context, grammar, register and speed also matter. Success in isolated drills does not guarantee success in use (skill acquisition theory, R17).
4. **Scheduling can differ by mode.** Evidence from each mode may need its own review state.
5. **Diagnosis needs separation.** If a learner fails application but passes recall, the next activity should differ from the case where recall fails.

Perception and production are likewise tracked separately ([proficiency-framework](proficiency-framework.md)).

Requirement: the shared learner model records assessment evidence with attribution to the relevant dimension, construct, subskill and assessment mode, while keeping observed performance, estimated ability and uncertainty distinguishable. Evidence must retain sufficient context and traceability to explain the resulting estimates. Learning items are content associated with constructs and subskills, not a substitute for them. The conceptual structure is an immediate decision ([OQ-006](../decisions/open-questions.md#oq-006)); implementation details are deferred ([OQ-006b](../decisions/open-questions.md#oq-006b)).

## Translation

Translation is one learning tool among several, not the foundation of every exercise. Exercises should also use meaning-focused input, production in the target language, and tasks that do not route through the native language ([requirements](../product/requirements.md)).

## Unresolved

Item granularity (word, collocation, construction, phoneme), the review algorithm ([OQ-007](../decisions/open-questions.md#oq-007)), and how evidence from different task types is combined.
