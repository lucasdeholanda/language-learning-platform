# Open Questions

Status: Canonical register of undecided items. Owner of decisions: architect (ChatGPT) with Lucas as final authority. When a question is decided, record the decision in a new file in this folder and mark the question resolved here; do not delete it.

Priority: **A** = needed at the first architectural review, **B** = needed before implementation of the affected area, **C** = can wait.

### OQ-001
**License.** Which license applies? Not assumed; no LICENSE file exists. Owner: Lucas. Priority A.

### OQ-002
**Technology stack.** Languages, frameworks, storage and hosting. Nothing selected. Priority A.

### OQ-003
**Learner profile.** Age range, goals, daily time, connectivity, accessibility needs, minors. See [target-learners](../vision/target-learners.md). Priority A.

### OQ-004
**Target platforms.** Web, mobile, desktop, or a subset; and their order. Priority A.

### OQ-005
**CEFR mapping method.** How internal estimates map to reported CEFR levels and how the mapping is validated. See [proficiency-framework](../pedagogy/proficiency-framework.md). Priority B.

### OQ-006
**Learner model design.** Item granularity, dimension set, how evidence from different task types combines, how uncertainty is represented. See [learning-model](../pedagogy/learning-model.md). Priority A.

### OQ-007
**Review scheduling approach.** Which algorithm family, and whether it is validated against learner data. See [learning-methods](../research/learning-methods.md). Priority B.

### OQ-008
**Curriculum authoring workflow.** Who writes and reviews content, tools, and quality gates. Priority B.

### OQ-009
**Content and data sources.** Frequency lists, corpora, texts, audio, with licensing. Priority B.

### OQ-010
**AI usage and providers.** Which capabilities use AI, which providers, hosted vs on-device, cost limits. See [ai-integration-principles](../architecture/ai-integration-principles.md). Priority B.

### OQ-011
**Research and linguistic validation.** Literature on Brazilian Portuguese acquisition and en-US/pt-BR contrastive issues has not been reviewed; the unverified references in [references](../research/references.md) need checking; who provides linguist and native-speaker review. Priority A.

### OQ-012
**Language varieties.** Which pt-BR and en-US varieties are the standard targets for text, audio and pronunciation; regional coverage. Priority B.

### OQ-013
**Offline and synchronization design.** Approach, conflict handling, which phase first delivers offline. See [offline-first-requirements](../architecture/offline-first-requirements.md). Priority A.

### OQ-014
**Privacy and legal.** Data collected, retention, third-party sharing, applicable laws (for example Brazilian and US privacy law, children's data rules). Needs legal input. Priority A.

### OQ-015
**Speech technology.** Speech recognition and synthesis capabilities, accuracy for the target accents, offline need. Priority B.

### OQ-016
**Accounts and business model.** Authentication, pricing, funding. Out of scope until decided. Priority C.

### OQ-017
**Evaluation of effectiveness.** How the product will be shown to improve proficiency (study design, external measures). See [assessment-and-evidence](../research/assessment-and-evidence.md). Priority B.

### OQ-018
**Accessibility and interface language.** Accessibility standards to meet; UI language(s). Priority B.

### OQ-019
**Repository governance.** Branching and review process, whether and when CI is introduced, who approves merges. Priority B.
