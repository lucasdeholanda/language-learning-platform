# Research Overview

Status: Draft, revised after Architectural Review 01 (proposed; not yet approved by Lucas). Entries are summaries to be checked against sources; no effect sizes are reproduced here.

## Purpose

Record which design choices rest on which kind of evidence, so the architect and future agents do not treat hypotheses as established facts.

## Evidence classification (E1–E4)

| Level | Meaning | Use in product |
|---|---|---|
| **E1 Strong empirical support** | Replicated experiments and/or meta-analyses | Default design basis; still subject to qualifiers |
| **E2 Established evidence and pedagogical foundations** | Widely used theoretical and pedagogical foundations; empirical support is indirect, mixed or outcome-specific | Design basis; validated in product testing |
| **E3 Promising evidence with implementation limitations** | Encouraging but early, narrow or implementation-dependent evidence | Candidate features; evaluate before relying on them |
| **E4 Product hypotheses requiring validation** | This project's own assumptions, including our own implementations of evidence-backed principles | Must be validated with learner data |

Where a method's evidence differs by outcome or mechanism, it is written as **E1/E2** and the split is stated in [learning-methods](learning-methods.md).

Classifications are editorial judgments by the architect and this repository, not findings of the cited studies.

### Not an evidence level

**CEFR** is an external proficiency framework used for reporting ([proficiency-framework](../pedagogy/proficiency-framework.md#external-reference-cefr)). It is not classified E1–E4.

### Relationship to the earlier T1–T4 scheme

The first draft used T1–T4. Review 01 replaced it with E1–E4. Carried over by direct mapping (T1→E1, T2→E2, T3→E3, T4→E4) unless Review 01 changed an item; items Review 01 did not address are marked "carried" below.

## Learning principle vs software implementation

Evidence that a **learning principle** works does not show that **our implementation** of it works. Each principle is therefore classified separately from the implementation hypothesis built on it.

| Learning principle | Principle level | Our implementation hypothesis | Implementation level |
|---|---|---|---|
| Spaced retrieval improves retention | E1 | A particular review-scheduling method (including machine-learned scheduling) improves proficiency for our learners | E4 |
| Corrective feedback helps | E1 | Automated or AI feedback of acceptable quality in a self-study app | E3/E4 |
| Pronunciation instruction helps | E1/E2 | ASR-based pronunciation assessment and feedback | E3 |
| Production and interaction support development | E2 | AI conversational tutoring | E3 |
| Separate knowledge types matter for diagnosis | E2 (rationale) | Our recognition/recall/application assessment design | E4 |

## Summary of methods

Details and qualifiers: [learning-methods](learning-methods.md). Citation keys (R#) are defined in [references](references.md).

| Method | Level | Key sources |
|---|---|---|
| Spaced (distributed) practice | E1 | R1 |
| Retrieval practice (testing effect) | E1 | R2, R11 |
| Explicit instruction beats mere exposure | E1 | R3 |
| Oral corrective feedback | E1 (with feedback-type qualifications) | R4 |
| Pronunciation instruction | E1/E2 (differentiated by training type) | R6, R7 |
| Extensive reading | E1/E2 (depends on outcome and implementation) | R8, R5 |
| Contextual vocabulary learning | E1/E2 (differentiated by mechanism) | R1, R2, R5, R18 |
| Comprehensible input | E2 | R13 |
| Noticing; output and interaction | E2 | R14–R16 |
| Skill acquisition (practice to fluency) | E2 (carried) | R17 |
| Task-based learning | E2/E3 (carried; not addressed in Review 01) | R19 |
| High-variability phonetic training | E2 (with transfer limitations) | R12 |
| Automatic speech recognition for pronunciation assessment | E3 | R10 |
| AI conversational tutoring | E3 | none selected yet |
| Machine-learned review scheduling, as implemented here | E4 | R9 (context only) |
| Multi-dimension proficiency model; separate recognition/recall/application assessment | E4 | see [assessment-and-evidence](assessment-and-evidence.md) |

## Limits of this review

- Written without a systematic literature search. Selection reflects well-known sources, not exhaustive coverage.
- Most meta-analyses concern English as the target language. Transfer to Brazilian Portuguese is an assumption; a targeted pair-specific review is now available in [brazilian-portuguese-american-english-review](brazilian-portuguese-american-english-review.md), but it is not systematic and requires qualified review ([OQ-011](../decisions/open-questions.md#oq-011)).
- Laboratory memory findings (spacing, testing) do not automatically predict long-term proficiency.
- Verification status of each reference is in [references](references.md); Review 01 changed no citation or verification label.
