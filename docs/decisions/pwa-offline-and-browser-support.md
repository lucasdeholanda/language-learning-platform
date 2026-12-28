# LLP-DEC-025 — PWA Offline Scope, Updates and Browser Support

**Decision ID:** LLP-DEC-025
**Status:** Approved design decision; acceptance criteria to be refined
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-010; V0-025

## Decision

The first beta guarantees one explicitly downloaded lesson, fully usable offline. A new app version waits for the learner's confirmation before activating. Supported browsers: Chrome on Windows, Chrome on Android and Safari on iOS; Firefox best-effort. Architecture rule: the service worker delivers the application, the local database owns learner data, the sync library delivers changes, and authentication stays cookie-only and same-origin; the service worker never caches authentication responses.

## Scope

PWA offline behavior, update flow and browser matrix.

## Rationale

GPT's PWA review: acceptance should rest on actual offline learning rather than installability.

## Alternatives and trade-offs

All lessons offline automatically; shell-only offline; idle-time or automatic update activation; Chrome-only or four-browser equal priority.

## Consequences

Acceptance criteria for V0-025 are rewritten around offline learning; no background-sync engine or second offline data architecture.

## Affected V0 items

V0-001, V0-025.

## Superseded decisions

Refines the browser matrix recorded in LLP-DEC-014.

## Remaining questions

Re-login after long offline periods; storage-quota behavior.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
