# V0-026 — Pilot Privacy, Consent and Operational Safeguards

Status: **Proposal for owner, privacy and legal review — not approved; no pilot or data collection authorized.**
Ticket: V0-026
Related: OQ-014, OQ-016, OQ-018, LLP-DEC-002, LLP-DEC-003, LLP-DEC-011–014, V0-001, V0-025, V0-027, V0-029
Scope: Initial closed, non-production pilot readiness only. This document is not legal advice or a privacy notice.

## 1. Purpose and hard boundary

Turn V0-026 into a reviewable set of safeguards before any pilot involving real people or personal learner data.

The initial learner scope remains adults aged 18+. This proposal does not expand that scope, authorize recruitment, authorize a pilot, approve an identity provider, or permit collection, synchronization, hosting or disclosure of real learner data.

**Current rule: no real learner data is to be collected or synchronized until OQ-014 is resolved, applicable legal review is obtained, the data flows and operational owner are approved, and Lucas separately authorizes the pilot.**

Synthetic data used for technical evaluation must remain fabricated and must not be derived from real people.

## 2. Proposed pilot shape

For the first pilot, prefer a small, invitation-only, time-bounded cohort over public signup.

Proposed constraints:
- Adults aged 18 or older only; age eligibility is confirmed without retaining a full date of birth unless counsel identifies a need.
- Explicit participant information before enrollment: purpose, what is collected, what is not collected, expected duration, known limitations, contact route, withdrawal and deletion process.
- No public discovery, social features, advertising, payments or behavioral marketing.
- No learner recordings, microphone capture, ASR, automated pronunciation scoring or speech-production assessment. These are outside the approved V0 scope.
- No runtime LLM or optional AI processing of learner submissions.
- No use of pilot data to train models or improve third-party services.
- No reuse of participant submissions as product content without separate, explicit rights and permission.
- Participation must not be represented as a validated efficacy study. V0-027's research protocol and external measures remain separate.

A narrower technical usability test using synthetic accounts and scripted scenarios is preferable while privacy, identity and hosting gates remain open.

## 3. Initial data inventory (proposed)

This is a candidate inventory for design and legal review, not a claim that the application currently collects these fields.

| Data category | Candidate contents | Proposed treatment |
|---|---|---|
| Account and identity | Internal learner ID, authentication subject, email if required for account recovery | Keep identity mapping separate from learning records; collect only fields required by the approved account model |
| Learning records | Attempts, answers, assessment outcomes, evidence provenance, estimates and review state | Treat as personal learner data; purpose-limit to delivering and evaluating the learning service |
| Content interaction | Content IDs/versions, completion and synchronization metadata | Avoid collecting unrelated clickstream or fine-grained behavioral analytics |
| Device/sync metadata | Device ID, sync cursor, app/schema version, operational timestamps | Use opaque IDs; avoid fingerprinting; document retention and access |
| Diagnostics | Error type, request/correlation ID, coarse client version | Exclude answer text, credentials, tokens and unnecessary identifiers from logs |
| Support | Participant's message and contact route | Store separately with restricted access and a defined deletion schedule |
| Accessibility preferences | Only a functional accommodation needed to operate the service | Avoid diagnoses or medical details; make optional and restrict access |
| Voice/media | None in the initial pilot | Do not collect or retain recordings |

An opaque or pseudonymous identifier is still personal data when it can be linked to a person. Pseudonymization is a safeguard, not anonymization.

## 4. Purpose, minimization and prohibited collection

Every field and event must have a documented purpose, necessity, recipient, retention period and deletion behavior before collection.

Do not collect by default:
- Full date of birth, government identifiers, precise location, contacts, advertising IDs or device fingerprints.
- Health, disability diagnosis, race, religion, political views, biometrics or other sensitive personal data.
- Audio/video recordings, microphone permissions or free-form personal narratives.
- Third-party account credentials or data unrelated to the learning service.
- Full request bodies or learner answers in infrastructure logs.

Free-text answers can unexpectedly contain sensitive personal information. Prefer constrained prompts, warn learners not to submit sensitive details, and define redaction/deletion handling for accidental submissions.

## 5. Legal basis, notice and consent

Before enrollment, obtain qualified privacy/legal review for the actual controller, processors, purposes, data categories, legal bases and participant rights.

Do not assume consent is automatically the correct or sufficient legal basis for every processing activity. The lawful basis, transparency obligations, records and any cross-border transfer requirements must be assessed for the actual operating arrangement.

The participant notice should explain in plain language:
- Who operates the service and how to contact the responsible party.
- The specific purposes and legal bases for each processing activity.
- Which data is required versus optional and what happens if it is withheld.
- Hosting location, service providers, subprocessors and international transfers, if any.
- Retention periods or clear criteria used to determine them.
- Access, correction, export, deletion, objection/withdrawal and complaint routes, as applicable.
- Security limitations, offline-device risks and what happens after withdrawal.
- That participation is voluntary and is not a substitute for formal language instruction or a validated proficiency certification.

Consent records, if consent is the selected basis for a purpose, should capture the notice/version, purpose, affirmative action and timestamp. Withdrawal must be as easy as enrollment and must not silently leave optional processing active.

## 6. Access control and security baseline

Required before real data:
- Separate participant identity from learner-content records where practical.
- Server-side authorization on every learner-scoped read and write; never trust client-supplied learner IDs.
- Deny-by-default access; least privilege for operators and reviewers.
- MFA for privileged accounts; no shared operator accounts.
- TLS for network transport and provider-supported encryption at rest, with key/secret ownership documented.
- Secrets stored outside source control and logs; rotate exposed or compromised credentials.
- Restricted production access with auditable administrative actions.
- Logs must not contain passwords, access tokens, raw learner responses or unnecessary personal data.
- Rate limits and abuse protections appropriate to the pilot.
- Dependency and vulnerability review before deployment; patch ownership and escalation path documented.
- Tested backup restore and deletion behavior, not merely successful backup creation.
- A documented process for access requests, account compromise, suspected disclosure and security incidents.

PowerSync replication is not authorization. The backend remains authoritative for principal-to-learner binding, authorization, validation and domain conflict rules.

## 7. Retention, deletion, correction and export

No numeric retention periods are selected here. They must be justified per category and approved before collection.

Create a schedule covering:
- Account/contact mapping.
- Attempts and source evidence.
- Derived estimates and review projections.
- Diagnostic and access logs.
- Support correspondence.
- Consent/notice records.
- Backups, replicas, local device copies and processor-held copies.

Deletion must cover active systems, replicas, exports and eventual backup expiry, with a documented and honest completion window. A deletion request must not be treated as complete merely because an account row was disabled.

The approved evidence model is append-only for integrity, but this does not override applicable erasure obligations. The implementation must distinguish correction/invalidation history from personal-data erasure. Define how legally required erasure is propagated to devices, server stores, search/index copies, processors and backups without retaining unnecessary identifying links. Any narrowly retained legal/audit record requires a documented legal basis, minimization and access restriction.

Provide a documented export in a usable, machine-readable format. The exact format and inclusion rules remain open.

## 8. Local-first and offline privacy

Offline storage increases the consequences of a lost, shared or compromised device. Before enabling real learner data:
- Explain that local data may remain on a device while offline and that remote deletion cannot take effect until it reconnects.
- Define sign-out, account switching, shared-device behavior and local-data clearing.
- Decide whether browser/device storage encryption is available and what its limits are; do not claim encryption at rest if it is not verified.
- Define behavior when OPFS is unavailable, quota is exhausted or storage is cleared.
- Ensure one learner cannot access another learner's local records through a shared browser profile.
- Define how deletion, correction and access revocation propagate after reconnection.
- Avoid storing credentials or long-lived secrets in local learner databases.

The PowerSync acceptance evaluation uses synthetic data only. Passing it does not resolve privacy or authorize real-data synchronization.

## 9. Pilot operations and participant safeguards

Before any pilot, name an accountable operator and backup contact, and document:
- Participant eligibility and enrollment/withdrawal procedure.
- Support contact, expected response window and escalation route.
- Incident triage, containment, evidence preservation and notification assessment.
- Data-subject request handling and identity verification that does not collect excessive data.
- Accessibility accommodation route and a way to report barriers.
- Known product limitations and unsupported capabilities.
- Pilot start/end dates, cohort cap, monitoring responsibilities and stop criteria.
- End-of-pilot data disposition and confirmation of deletion/retention actions.

Stop enrollment and suspend affected processing if there is suspected cross-learner access, material data loss, unauthorized disclosure, inability to honor deletion/withdrawal, or an unapproved data flow.

## 10. Third parties and hosting dependencies

Maintain a processor/subprocessor register with purpose, data accessed, region, retention, security assurances, contractual terms, support access and deletion/return process.

Hosting selection must consider:
- Data residency and international transfer implications.
- Database, object storage, backups, logs and support access regions separately.
- Encryption, access controls, auditability and incident notification.
- Data export and complete deletion, including backups.
- Availability, recovery objectives, restore testing and service limits.
- Cost at pilot scale and a credible migration path.
- Whether the free tier permits the intended use and provides acceptable operational guarantees.

Do not choose a provider solely because its free tier is attractive. No hosting provider, region, processor or production account is approved by this proposal.

## 11. Accessibility and participant wellbeing

The pilot must not imply that current V0 supports writing, speaking, fluency or pronunciation production. Follow the approved V0-011A capability limits.

Before enrollment:
- State supported and unsupported activities honestly.
- Provide a contact route for accessibility barriers.
- Avoid requiring disclosure of a diagnosis to request a practical accommodation.
- Ensure participants can stop without penalty.
- Avoid streak pressure, public ranking or manipulative engagement mechanics.
- Do not use pilot performance to make consequential decisions about employment, education or eligibility.

## 12. Decisions and evidence still required

| Item | Required evidence/decision | Owner |
|---|---|---|
| Controller and legal basis | Legal review of actual operating entity, purposes and processing | Lucas + qualified counsel |
| Data map | Field/event-level inventory mapped to client, API, database, logs, backups and processors | GPT design; implementation evidence later |
| OQ-016 identity | Account lifecycle, authentication, recovery, shared-device and learner-linking decision | Lucas |
| OQ-014 privacy | Approved purposes, legal bases, rights, retention, deletion, sharing and transfer rules | Lucas + qualified counsel |
| OQ-018 accessibility | Applicable standard, interface language and accommodation process | Lucas |
| Hosting | Provider, region, operational owner, cost cap and processor review | Lucas |
| Security operations | Named operator, privileged access, incident and recovery procedures | Lucas |
| Pilot authorization | Cohort, protocol, notice, safeguards, dates and explicit go/no-go | Lucas |

## 13. Acceptance checklist for V0-026

V0-026 is not complete until all are evidenced:
- [ ] Legal review obtained where required; no unresolved material legal question.
- [ ] Data inventory and purpose/legal-basis map approved.
- [ ] Data minimization and prohibited-data rules implemented and verified.
- [ ] Participant notice and consent/withdrawal flow approved and tested where applicable.
- [ ] Retention, correction, deletion and export schedules approved and tested.
- [ ] Identity, access control and privileged-operation model approved and tested.
- [ ] Processor/subprocessor and transfer review complete.
- [ ] Local/offline privacy behavior, shared-device and deletion propagation tested.
- [ ] Incident response, support and operational ownership named and rehearsed.
- [ ] Accessibility and capability limitations disclosed.
- [ ] End-of-pilot disposition and stop criteria approved.
- [ ] Lucas has separately authorized the pilot.

## 14. Status

This is a proposal to make the V0-026 work reviewable. It does not resolve OQ-014, OQ-016 or OQ-018; provide legal advice; select a hosting provider; authorize deployment, recruitment, data collection, personal-data synchronization or a pilot.

Next design work should map this proposal against the actual application data flows once those flows are specified. Legal review and owner decisions are external prerequisites, not tasks GPT or Claude can substitute for.
