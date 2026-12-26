# Game Open Questions

Status: **Open**. These questions are not approved decisions. Lucas is the final product owner; the architect should make recommendations with trade-offs.

## Product identity and scope

### GLQ-001 — Repository and product boundary

**Proposal:** keep the game as a separate product track within the existing language-learning-platform repository while its concept and relationship to the shared learning engine are being validated.

Open: when the game becomes a distinct implementation with its own release lifecycle, does it need a dedicated repository? Avoid splitting the planning docs until there is a concrete benefit.

### GLQ-002 — Game identity and name

What is the game's working title, genre promise, visual identity and narrative premise? "Language-Learning RPG" is a descriptive placeholder, not a final name.

### GLQ-003 — First audience and language direction

**Proposal:** adult pt-BR speakers learning en-US, beginner level, for the first vertical slice.

Open: should the first tested cohort be complete beginners, existing A1 learners, or a mix? The parent platform initially supports both en-US → pt-BR and pt-BR → en-US.

### GLQ-004 — Target scope

What is the first release target: a small vertical slice, an A1 campaign, or a broader A1–A2 product? The vertical slice should be the default until validated.

## Game design

### GLQ-005 — Genre and setting

Is the preferred experience fantasy RPG, science fiction, contemporary adventure, or another setting? Which world makes common language tasks feel natural rather than contrived?

### GLQ-006 — Combat model

Should combat be turn-based, pauseable real-time, deck/command-based, tactical grid combat or something else?

**Recommendation:** begin with turn-based or pauseable tactical combat to give learners time to interpret language. Test a small encounter before committing.

### GLQ-007 — Language as a world rule

Which parts of the interface are target-language-first? Current proposal: all in-world language starts in the target language; settings, accessibility controls and optional explanations may use the player's preferred interface language.

How visible should contextual scaffolds be, and when can they be reduced?

### GLQ-008 — Player language production

Which forms of production are required in the first game: selecting meaningful responses, constructing phrases, free text, speech, or a staged combination?

**Recommendation:** first validate meaningful text/phrase construction. Do not make speech recognition a dependency of the initial slice.

### GLQ-009 — Speaking and pronunciation

When should microphone input be introduced? Which speech service, evaluation method, accent coverage, privacy handling and offline requirements would be acceptable?

This depends on the parent platform's speech technology question and requires a separate validity review.

### GLQ-010 — Session length and pacing

What is the desired ordinary session length? How should the game support short sessions without making them feel like incomplete quests?

### GLQ-011 — Game challenge and language difficulty

How should combat difficulty, narrative difficulty and language difficulty interact? Current proposal: they are separately adjustable and measured.

### GLQ-012 — Failure and recovery

What happens when the player misunderstands a message or produces an incorrect phrase? Failure should be meaningful, recoverable and instructive, not a punishment loop.

### GLQ-013 — Multiplayer and social play

Is multiplayer important to the concept, or should the first product remain single-player? Multiplayer would add compelling communication opportunities but substantially expand scope, moderation and networking requirements.

## Platform and production

### GLQ-014 — Target platforms and controls

PC, mobile, browser, console or a subset? Which platforms best support reading, listening, text production and optional speaking? See the parent platform's OQ-004.

### GLQ-015 — Accessibility

How will the game support captions, audio controls, text scaling, color and contrast, input alternatives, motor needs and different processing speeds? See the parent platform's OQ-018.

### GLQ-016 — Content authoring and review

Who authors and validates dialogue, audio, quests, item descriptions and game-specific language tasks? How are revisions versioned and reviewed?

This must integrate with the parent platform's content provenance and validation requirements.

### GLQ-017 — Technology and engine

Which game engine, content pipeline, runtime architecture and deployment approach should be used? No technology is selected. Resolve only after the vertical slice and platform requirements are clearer.

### GLQ-018 — Evaluation and release claims

What evidence is sufficient to claim that the game improves language learning? Which outcomes, comparison condition, sample, intervention duration and delayed tests are necessary?

The parent platform's effectiveness question OQ-017 remains relevant.
