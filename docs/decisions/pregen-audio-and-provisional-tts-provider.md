# LLP-DEC-030 — Pre-generated Audio and Provisional TTS Provider

**Decision ID:** LLP-DEC-030
**Status:** Approved design decision; listening test not performed
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-006; V0-018

## Decision

Audio is generated during content preparation and published as immutable release assets; there is no runtime TTS and no on-device TTS in the MVP. Published audio is independently addressable. Azure Neural TTS is the provisional provider, subject to a listening test of about 30 representative English sentences (contractions, questions, numbers, difficult consonants, common pt-BR pronunciation interference); Lucas listens before any provider is committed. Offline audio caching waits for the PWA client.

## Scope

Audio generation and delivery.

## Rationale

GPT's review: keeps runtime independent of AI services and allows approval and licensing of each asset.

## Alternatives and trade-offs

Amazon Polly; ElevenLabs; Kokoro self-hosting (voice-provenance questions); runtime TTS.

## Consequences

Azure is not selected permanently. Whether the output is acceptable for the intended en-US and pt-BR content is decided by the listening test.

## Affected V0 items

V0-017, V0-018.

## Superseded decisions

Refines LLP-DEC-006 (TTS-first scope).

## Remaining questions

Final provider and licensing terms; whether learners download whole lessons or cache recently used ones.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
