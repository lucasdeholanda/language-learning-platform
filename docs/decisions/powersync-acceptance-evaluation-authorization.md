# PowerSync Acceptance Evaluation Authorization
Work item: LLP-ARCH-013 — Record bounded PowerSync evaluation authorization

Decision ID: LLP-DEC-013
Status: Closed for the selected private beta — PowerSync evaluation no longer required (26/12/2026). Historical authorization retained; no own-sync work is authorized by this record.

## Closure by LLP-DEC-018

Lucas selected Mac + application-owned sync API + PostgreSQL. The PowerSync-specific evaluation authorization is therefore unused and closed for this beta. Do not execute remaining PowerSync-specific evaluation tasks for this beta. Nothing in this closure authorizes own-sync implementation, local commands, installs, containers, database changes or deployment.

## Historical decision

Date: 22/12/2026
Approver: Lucas
Related: LLP-DEC-011, LLP-DEC-012, V0-002A, V0-006; PowerSync acceptance evaluation plan

undefined

Lucas authorizes the bounded PowerSync technical acceptance evaluation required by LLP-DEC-011, as a separate pre-implementation activity.

Authorization is limited to synthetic/fabricated test data, an isolated non-production environment, local-only execution and locally hosted services where separately approved. No cloud resources, paid services, production accounts, external learner-data flows, CI, GitHub Actions, product workspace changes or deployment are authorized.

## Local execution approval boundary

This decision authorizes the evaluation in principle, not local installation or execution. Any task that installs software/dependencies, changes machine configuration, creates or modifies files, starts/stops local services, creates databases/containers, opens firewall ports or runs browser automation must be issued as a separate exact runner task and marked **REQUIRES LUCAS APPROVAL**. No local command is authorized by this decision alone.

## Required evaluation scope

1. Persistent OPFS-backed storage in the intended desktop and phone browser matrix.
2. Local writes surviving reload, browser restart and offline use, with explicit handling of unsupported storage and quota failure.
3. No silent in-memory or IndexedDB fallback being represented as meeting the selected OPFS requirement.
4. Synthetic synchronization through a local, non-production PowerSync Service and synthetic PostgreSQL source/bucket storage.
5. Retry, idempotency, rejected-write recovery, principal/data isolation, multi-device convergence, schema evolution and append-only evidence preservation.
6. Honest browser/device support claims, including Safari/iOS limitations.

Record exact SDK/service/database/browser/OS versions, commands, logs, outcomes, limitations and exit codes.

## Pass/fail and next action

- **PASS:** all mandatory criteria pass on every proposed supported browser class. Report evidence and request separate implementation authorization; passing does not authorize implementation.
- **CONDITIONAL:** any browser class is unsupported or a test remains unverified. Return to Lucas with limitations and a support-matrix proposal; do not silently weaken durability requirements.
- **FAIL:** data loss, silent memory fallback, cross-principal exposure, non-idempotent duplicate writes, unrecoverable rejected writes, evidence mutation/loss or unsafe schema evolution. Stop and present remediation versus the application-owned synchronization fallback.

No automatic provider substitution is permitted. A failed evaluation returns to Lucas for a new decision.

## Explicit exclusions

No cloud service, paid plan, external hosting, production account, real learner data, product code, workspace changes, CI, PR, merge or deployment is authorized.

## Approval record

Lucas explicitly authorized the bounded evaluation on 22/12/2026: synthetic data only, isolated non-production, no cloud resources and no CI. Local installation and service execution remain separately approval-gated.