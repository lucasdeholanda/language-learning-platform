# LLP-DEC-035 — Local Compose and CI Policy

**Decision ID:** LLP-DEC-035
**Status:** Approved design decision; PowerSync cleanup not performed
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-013; LLP-DEC-015

## Decision

The active local Docker topology is a PostgreSQL-only Compose, with Fastify running on the host. PowerSync acceptance plans and relevant configuration are archived as historical evidence; obsolete active configuration and dependencies are removed in a separately approved task. CI is designed around disposable PostgreSQL 18 integration testing, but implementation is deferred until separately approved.

## Scope

Local development infrastructure.

## Rationale

GPT's Docker review: keep a small dependable PostgreSQL environment for the application-owned sync API.

## Alternatives and trade-offs

Fastify and PostgreSQL both in Compose; deleting all PowerSync material; CI immediately.

## Consequences

No container, volume, publication, replication-slot or WAL change is authorized by this record.

## Affected V0 items

V0-002A, V0-028, V0-029.

## Superseded decisions

Narrows LLP-DEC-015 (local Docker deployment files) to the PostgreSQL-only topology.

## Remaining questions

Timing of the PowerSync cleanup task; CI approval.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
