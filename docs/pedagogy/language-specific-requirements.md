# Language-Specific Requirements

Status: Draft. The contrastive areas below are preliminary. The targeted evidence review is in [Brazilian Portuguese and American English Research Review](../research/brazilian-portuguese-american-english-review.md). Findings remain subject to qualified review by linguists and native-speaker educators; the review is not a systematic review or an approved syllabus ([OQ-011](../decisions/open-questions.md#oq-011)).

## Configurations

| ID | Learner native language | Target | Target variety |
|---|---|---|---|
| en-US → pt-BR | American English | Brazilian Portuguese | Standard Brazilian variety; regional variation open |
| pt-BR → en-US | Brazilian Portuguese | American English | General American; regional variation open |

Choice of target varieties, audio accents and dialect coverage: [OQ-012](../decisions/open-questions.md#oq-012).

## en-US → pt-BR: preliminary areas needing attention

- Pronunciation: nasal vowels and diphthongs; rhotic consonants; vowel quality in unstressed syllables.
- Grammar: gender and number agreement; verb conjugation across tenses and moods; subjunctive; *ser* vs *estar*; use of the personal infinitive.
- Pragmatics and register: gap between spoken and written/formal norms; second-person forms (*você*, *tu*) and regional variation.
- Orthography: accents and diacritics; spelling is more regular than English.

## pt-BR → en-US: preliminary areas needing attention

- Pronunciation: English vowel contrasts; consonants not present in Portuguese; word-final consonant clusters; stress and rhythm; irregular spelling-to-sound mapping.
- Grammar: articles; auxiliary *do*; phrasal verbs; tense and aspect choices; word order in questions.
- Vocabulary: false cognates; collocations.
- Pragmatics: politeness conventions and indirectness.

## Extension model (requirement)

Adding a language direction means supplying, as configuration and content rather than engine changes:

1. Phonological inventory and pronunciation training targets.
2. Orthography and text handling rules.
3. Grammar inventory and sequencing.
4. Vocabulary and frequency data with license information.
5. Curriculum content and assessment items.
6. CEFR alignment notes ([proficiency-framework](proficiency-framework.md)).
7. Native-language-specific interference notes (the pair matters, not only the target language).

Each language *pair* may need its own contrastive configuration. Technical representation: [language-agnostic-design](../architecture/language-agnostic-design.md).
