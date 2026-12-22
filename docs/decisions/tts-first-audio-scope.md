# TTS-First Audio Scope

Decision ID: LLP-DEC-006
Status: Approved
Date: 22/12/2026
Resolves: D-04; updates OQ-015

## Decision

V0 uses text-to-speech (TTS) initially for supported learning audio. Human-sourced recordings are a desired future improvement, not a V0 commitment or release prerequisite.

The learning domain and activities must remain decoupled from the audio source. A small media abstraction should permit approved audio assets to be supplied by TTS-generated files initially and potentially by reviewed human recordings later.

## Boundaries

This decision does not select a TTS provider or engine, voice, accent, synthesis timing, runtime versus pre-generated delivery, caching policy, or offline synthesis capability. Cloud TTS must not be assumed to work offline. Pre-generated and versioned TTS assets may be evaluated as an offline-compatible option.

Human recordings require future decisions on sourcing, licensing, speaker metadata, review, versioning and distribution. ASR, automated pronunciation scoring and learner audio recording are not approved by this decision. Learner recording or processing requires OQ-014 privacy, consent, retention, access and review requirements first.

OQ-015 remains open for TTS provider/engine, target varieties, quality, delivery model, offline behavior, caching and fallback, plus any future human-recording or speech-recognition scope.

## Consequences

- V0-017 must specify and review the TTS audio assets included in approved content releases.
- V0-018 must support the approved TTS-first asset/playback path and must not blanket-exclude TTS.
- Media metadata must support language variety, voice/speaker characteristics, content version, provenance and licensing as applicable.
- No offline TTS promise may be made until the selected delivery model is tested.

## Approval

Approved by Lucas on 22/12/2026 with the qualifications above.