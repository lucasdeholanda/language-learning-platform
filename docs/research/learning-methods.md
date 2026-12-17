# Learning Methods

Status: Draft, revised after Architectural Review 01 (proposed). Levels are defined in [research-overview](research-overview.md). Keys (R#) are in [references](references.md). How methods combine in the product: [learning-model](../pedagogy/learning-model.md).

Each entry states evidence for the **principle**. Evidence for a specific software implementation is separate and is listed under E3/E4.

## E1 — Strong empirical support

**Spaced repetition (distributed practice).** A large meta-analysis of verbal recall tasks found spacing benefits and that the best gap between study sessions depends on how long the material must be retained (R1). *Qualifier:* the studies are mainly memory tasks, not full L2 proficiency outcomes.

**Retrieval practice.** Testing versus restudy improves later retention, with the size of the effect moderated by factors such as how effortful the retrieval is (R2). A reanalysis of Dunlosky et al.'s ten techniques reported practice testing and distributed practice as the most effective, with the caveat that most studies measured factual outcomes (R11). *Qualifier:* general-education evidence; L2-specific transfer is assumed.

**Explicit instruction.** A research synthesis found that focused L2 instruction produces substantial and durable gains, and that explicit approaches outperformed implicit ones (R3, as summarized in secondary sources; read the original before relying on specifics). *Qualifier:* measures in many included studies favor explicit knowledge.

**Oral corrective feedback.** A meta-analysis of classroom studies supports corrective feedback, and indicates feedback type matters (R4). *Qualifications:* effectiveness depends on feedback type, which this repository has not yet characterized in detail; the evidence is from classroom studies with teacher-learner interaction; transfer to a self-study app is unvalidated.

## E1/E2 — Evidence differs by outcome, mechanism or training type

**Extensive reading.** *E1* for the general effect on reading proficiency, from a meta-analysis (R8). *E2* for other outcomes and for specific implementations (for example vocabulary growth or fluency from a given graded-reading design); corpus work shows large amounts of input are needed for repeated exposure to mid-frequency words (R5). *Qualifier:* primary studies have design limitations.

**Pronunciation instruction.** *E1* for the general finding that instruction helps, and that measured effectiveness depends on how pronunciation is measured (R6, R7). *E2* when differentiated by training type (for example perception versus production training, or feedback mode), which this repository has not reviewed. *Qualifier:* controlled, monitored tasks show larger gains than spontaneous speech (direction per R7 abstract; confirm).

**Contextual vocabulary learning.** *E1* for the memory mechanisms involved: spaced, effortful retrieval of words (R1, R2). *E2* for incidental acquisition through meaningful input and task-induced involvement (R5, R18). Which mechanism a given exercise relies on must be stated.

## E2 — Established evidence and pedagogical foundations

- **Comprehensible input** (R13): learners need input they can mostly understand. Claims that input alone is sufficient are contested.
- **Noticing** (R14): conscious attention to form supports acquisition.
- **Output and interaction** (R15, R16): producing language and negotiating meaning contribute to development.
- **Skill acquisition** (R17, carried): practice moves declarative knowledge toward fluent use.
- **High-variability phonetic training** (R12, partly verified): perception training with many voices may improve production. *Limitation:* transfer from perception to production is uncertain; verify details.
- **Task-based learning** (R19, carried; E2/E3 pending architect confirmation): meaningful tasks drive language use. Evidence is mixed; implementation varies widely.

## E3 — Promising evidence with implementation limitations

- **Automatic speech recognition (ASR) pronunciation assessment.** A meta-analysis reports a medium overall effect on pronunciation, with moderators (R10). Reliability across accents and for Portuguese is unknown.
- **AI conversational tutoring.** No evidence base has been reviewed here. Classified E3 by the architect's review; sources still to be selected.

## E4 — Product hypotheses requiring validation

**Machine-learned review scheduling (our implementation).** A published model predicts recall and improved engagement in an operational test (R9). Engagement is not proficiency, results are vendor-reported, and the study is not evidence for our implementation. The underlying principle (spacing, retrieval) is E1.

| ID | Hypothesis | Validation idea (not a plan) |
|---|---|---|
| H1 | Separately assessing recognition, recall and application gives more diagnostic review scheduling than one mastery score | Compare predictive accuracy of delayed tests |
| H2 | A multi-dimension learner model places learners better than a single CEFR-like level | Compare against external tests |
| H3 | Learners accept explicit grammar instruction paired with retrieval practice | Usability and retention testing |
| H4 | AI feedback on writing and speech is accurate enough after review gating | Expert audit of samples |
| H5 | Offline-first study increases consistent practice | Usage and outcome data |
| H6 | Our review-scheduling implementation improves delayed-test proficiency over a simpler baseline | Controlled comparison |

New hypotheses are added here only, not duplicated elsewhere.
