# Offline-First Requirements

Status: Draft. Requirements only; synchronization design is open ([OQ-013](../decisions/open-questions.md#oq-013)).

## Requirements

1. **Core study offline.** Reviewing items, completing downloaded lessons, reading and listening to downloaded content, and recording learner evidence work without a connection.
2. **Local evidence retention.** Evidence recorded offline is not lost and is synchronized later.
3. **Synchronization.** State changes on multiple devices converge without silently discarding learner evidence. Conflict behavior must be defined.
4. **Review scheduling offline.** Scheduling uses locally available learner state.
5. **Content availability.** Learners can choose or be offered content to download. Storage limits are respected.
6. **Features that may need connectivity.** Live AI tutoring, cloud speech services and content updates may require a connection. They must fail clearly and not block core study.
7. **Content integrity.** Downloaded curriculum content is versioned so evidence is tied to the content version it came from.
8. **Privacy on device.** Locally stored learner data is subject to the privacy policy to be defined ([OQ-014](../decisions/open-questions.md#oq-014)).

## Open

Which platforms are targeted ([OQ-004](../decisions/open-questions.md#oq-004)), whether speech recognition is needed offline, how clock differences between devices are handled for scheduling, and how learner-model recomputation is split between device and server.
