# LLP-DEC-019 — Identity and Account Lifecycle

**Decision ID:** LLP-DEC-019
**Status:** Approved design decision; implementation not yet accepted
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-018; OQ-014; V0-008

## Decision

Keep the application-owned identity model: single-use invitations, Argon2id password hashing, first-party EdDSA access tokens, rotating hashed refresh tokens, one principal per learner. Add a `kid`-based signing-key ring with normal rotation and emergency revocation. Browser sessions use a same-origin refresh-cookie flow: the long-lived refresh credential is stored only in an HttpOnly, Secure, SameSite=Strict cookie, with its cookie path restricted to the session endpoints; the short-lived (15-minute) access token is returned to the page, held in page memory, and sent as a Bearer token. Page JavaScript must never read or persist the refresh credential. The service worker must not cache authentication responses. Account deletion is a lifecycle: immediate disablement and session revocation, then coordinated deletion/anonymization of learner data (including the change feed) with documented backup retention. `/v1/export` stays out of the public API for now; export is an operator-assisted procedure until the endpoint is validated and completed before any wider beta.

## Scope

Identity, sessions, key management, deletion and export for the private beta.

## Rationale

GPT's identity review kept the architecture and found the main gaps in key rotation, consistent account-state enforcement, and a complete deletion lifecycle. A dedicated key-management service or external identity provider is unnecessary for 1–3 testers.

## Alternatives and trade-offs

Single manually replaced key (invalidates all tokens); external key service (unneeded complexity); immediate hard delete (ignores backups and retention exceptions); fully manual deletion until public beta; exposing the unvalidated export endpoint now; removing export; storing the refresh credential in page-accessible storage; or using cookie authentication for every API request (which would require broader CSRF protection and a different request/authentication boundary).

## Consequences

The key ring, deletion lifecycle and operator export procedure must be designed and built before real learner data (OQ-014). The browser flow protects the long-lived refresh credential from page JavaScript but does not make the short-lived access token inaccessible to JavaScript. State-changing API requests use the Bearer access token; refresh uses the HttpOnly cookie and same-origin protections. This is not a claim that all API authentication is cookie-based.

## Affected V0 items

V0-008, V0-009, V0-026, V0-027.

## Superseded decisions

None.

## Remaining questions

Deletion coverage of backups; export format; key-rotation cadence. Implementation review is separate (see below).

## Implementation status

The application-owned sync server source has passed GPT's source-level review of the supplied excerpts, including the mutation immutability guard, public export-route removal, fail-closed token-auth configuration, refresh handling, tombstone feed behavior, pull/snapshot recovery and logging safeguards. Claude reports 336/336 tests passing against throwaway PostgreSQL 18.7; GPT did not independently execute the suite. The source remains uncommitted and this record does not authorize its commit. The PWA integration gates remain pending, including real-browser two-tab refresh, Web Locks bootstrap and cross-tab storage acceptance. The JWT signing-key ring and sync-cursor HMAC key ring are distinct mechanisms; both must follow their respective approved rotation rules.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
