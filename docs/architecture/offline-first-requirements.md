# Offline-First Requirements

Status: Requirements draft. Direction approved by [LLP-DEC-003](../decisions/local-first-synchronization.md): local-first with backend synchronization. Detailed synchronization design remains open under [OQ-013](../decisions/open-questions.md#oq-013).

## Requirements

1. **Core study offline.** Reviewing items, completing downloaded lessons, reading and listening to downloaded content, and recording learner evidence work without a connection.
2. **Local evidence retention.** Evidence recorded offline is not lost and is synchronized later.
3. **Synchronization.** State changes on multiple devices converge without silently discarding learner evidence. Conflict behavior must be defined.
4. **Review scheduling offline.** Scheduling uses locally available learner state.
5. **Content availability.** Learners can choose or be offered content to download. Storage limits are respected.
6. **Features that may need connectivity.** Live AI tutoring, cloud speech services and content updates may require a connection. They must fail clearly and not block core study.
7. **Content integrity.** Downloaded curriculum content is versioned so evidence is tied to the content version it came from.
8. **Privacy on device.** Locally stored learner data is subject to the privacy policy to be defined ([OQ-014](../decisions/open-questions.md#oq-014)).

## Direction approved; details open

The first usable V0 is local-first with backend synchronization. This is a scope decision, not a protocol or implementation design.

## Open

The initial target platform is a web-first PWA ([LLP-DEC-010](../decisions/web-first-pwa.md)); supported browser/device matrix and storage durability remain to be specified. Stable learner/device/record identity semantics; API and synchronization protocol; device/server responsibilities; conflict and convergence rules; retry/idempotency behavior; recovery and migration; clock differences between devices for scheduling; learner-model recomputation between device and server; and privacy/legal requirements under [OQ-014](../decisions/open-questions.md#oq-014). ASR is not approved; TTS-first audio is governed by [LLP-DEC-006](../decisions/tts-first-audio-scope.md).
