# LLP-DEC-020 — Beta Operations and Recovery

**Decision ID:** LLP-DEC-020
**Status:** Approved design decision; backup mechanism not designed
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-018 (operational defaults); OQ-014

## Decision

During the synthetic-data beta, backups are dormant: no scheduled or active backup process. Before any real learner data is admitted, an encrypted off-device backup and a successful restore drill are a hard gate. Keep separate access logs, audit events and synchronization history, with narrowly defined event schemas, no learner-content logging and no request-body logging. Migrations are forward-only, checksummed, serialized and applied by explicit invocation; they do not run automatically on API startup, and each production migration needs separate operator confirmation.

## Scope

Operations of the beta API and its database.

## Rationale

Keeps operational safety mechanisms while removing unnecessary complexity; matches Lucas's earlier no-backups choice for synthetic data and blocks real data until recovery is proven.

## Alternatives and trade-offs

Scheduled backups now (declined by Lucas for synthetic data); auto-migrate on startup (unsafe); one combined log stream.

## Consequences

Data loss on the beta host is accepted for synthetic data only. Backup destination and key ownership must be decided before real data.

## Affected V0 items

V0-008, V0-026, V0-029.

## Superseded decisions

Narrows the backup defaults recorded in LLP-DEC-018 §6 to the synthetic-data beta only.

## Remaining questions

Backup destination and key ownership; audit retention period (before real data).

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
