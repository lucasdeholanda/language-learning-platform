# LLP-DEC-022 — Hosting and Runtime Topology

**Decision ID:** LLP-DEC-022
**Status:** Approved design decision; provider, budget and deployment procedure open
**Date:** 28/12/2026
**Approver:** Lucas ("Approve all", 28/12/2026), on GPT's feature-review recommendation
**Source:** LLP-FEATURE-REVIEW (GPT), consolidated by Claude and approved by Lucas
**Related:** LLP-DEC-018; V0-029

## Decision

R$0 is a development constraint only. When external testers are onboarded, run one small paid VPS with Fastify serving the PWA and connecting to PostgreSQL on the same origin. Deployment is manual; no CI. This supersedes the Mac-hosted beta topology and Tailscale assumption of LLP-DEC-018 for the beta; DEC-018 is preserved as historical evidence and is not erased.

## Scope

Beta runtime and hosting topology.

## Rationale

GPT's hosting review: a permanent R$0 requirement forces unreliable hosting or delays testers; a conventional VPS with one origin keeps cookie-only auth simple.

## Alternatives and trade-offs

Strict R$0; free cloud VM (capacity and reclamation risk); Cloudflare Pages plus separate API and database (routing complexity); continued Mac hosting.

## Consequences

A small recurring cost appears when external testers join. Local development and tests continue at no cost. The Mac/Tailscale steps are not part of the beta plan.

## Affected V0 items

V0-002A, V0-002B, V0-029.

## Superseded decisions

LLP-DEC-018 Mac-hosted topology and Tailscale assumption (superseded for the beta; original record preserved).

## Remaining questions

Hosting provider; actual monthly budget (Lucas's earlier range was about R$5–15); transition from local testing to externally accessible beta; deployment and rollback specification.

## Implementation status

Not implemented. This record approves a design direction only.

## Authorization boundaries

This record does not by itself authorize application implementation, commits, pushes, pull requests, CI, deployment, dependency installation, account creation or the use of real learner data. OQ-014 remains a hard gate before personal learner data.
