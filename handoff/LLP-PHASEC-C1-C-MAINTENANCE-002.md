# LLP-PHASEC-C1-C-MAINTENANCE-002 — Deferred publication maintenance and recovery plan

**Status:** DEFERRED — NOT APPROVED — NOT EXECUTABLE  
**Repository:** lucasdeholanda/language-learning-platform  
**Target branch:** design/v0-plan-revision-2  
**Historical predecessor:** handoff/LLP-PHASEC-C1-C-MAINTENANCE-001.md (preserved; do not execute as a shortcut)

## Summary for Lucas

Publication narrowing is deliberately deferred until issuer enforcement is resolved and the authoritative sync-table allowlist is established.
The current PostgreSQL setting max_slot_wal_keep_size=-1 is unbounded; the proposed local evaluation cap is 1 GB, but no WAL setting change is authorized here.
The existing slot powersync_1_5321 and active PowerSync stream must be preserved; slot deletion/recreation and automatic resynchronization are prohibited.
This is a gated runbook, not execution approval: Claude must run nothing from this document until all prerequisites pass and a separate exact maintenance task is approved.

## 1. Current evidence and decisions

Latest read-only local evidence:
- PostgreSQL 18.7 is running in the local synthetic-data evaluation.
- max_slot_wal_keep_size=-1, so there is no configured upper bound on WAL retained for replication slots.
- PowerSync remains running and streaming through logical slot powersync_1_5321.
- Publication powersync is currently FOR ALL TABLES.
- The earlier C1-C corrective preflight stopped at active-slot and active-walsender gates; it made no mutation.
- MAINTENANCE-001 is not approved and must not be executed.

Publication breadth is independent of the issuer blocker, but narrowing before the authenticated sync contract and table allowlist are established risks excluding required tables. Therefore do not narrow now.

## 2. WAL-retention policy

For this disposable local synthetic-data evaluation, the proposed policy is finite max_slot_wal_keep_size=1024MB (1 GB), with monitoring of free disk space, slot WAL status, and safe_wal_size. A limit breach may invalidate the slot and require controlled fresh synchronization; recovery must be planned, not improvised.

This is a local starting policy, not production sizing or a guarantee. Do not copy it to production without workload, outage-duration, WAL-generation, and disk-capacity analysis.

**Lucas must explicitly decide whether to adopt the 1 GB cap before any configuration change.** This document does not change the setting, restart PostgreSQL, or authorize a config edit. If Lucas approves, publish a separate exact configuration task that identifies the setting's source/persistence, records effective/configured values without secrets, checks disk headroom, changes only the intended local setting, verifies the effective value and PostgreSQL health, defines rollback, and checks slot validity afterward.

Until that separate task is approved and verified, the observed value remains -1. No publication-maintenance operation may proceed while retention risk is unreviewed.

## 3. Required prerequisites before publication maintenance

All must pass before GPT publishes an executable maintenance task:

1. **Issuer:** C1-B has a supported native PowerSync-side issuer-validation solution proven against an immutable candidate version/configuration. API-side validation is not a substitute.
2. **Authentication integration:** intended authenticated sync is implemented and acceptance/rejection behavior verified in a controlled evaluation.
3. **Table allowlist:** exact tables required by the MVP authenticated sync design are documented and approved. Derive from the actual sync contract; do not guess from the fixture.
4. **WAL:** Lucas decided the local retention policy; if approved, its separate configuration task passed and current slot/WAL headroom is healthy.
5. **Runtime:** fresh read-only preflight identifies exact PostgreSQL/PowerSync containers, publication, slot, sender, and health. Old runtime values are not current evidence.
6. **Maintenance approval:** Lucas approves the exact future task, including temporary PowerSync unavailability and publication mutation.

Until every gate passes, leave publication unchanged and PowerSync running.

## 4. Future maintenance objective

After the prerequisites pass, a separately published executable task may:
- quiesce only the existing PowerSync service;
- verify the same logical slot remains present, valid, and inactive;
- transactionally narrow publication powersync to the approved allowlist;
- verify publication metadata and exact membership;
- start only the same existing PowerSync service container;
- verify the same slot resumes streaming and authenticated sync remains healthy.

The eventual table list, SQL, container identities, and exact commands must be generated from then-current evidence. Do not copy the old one-table target public.llp_test_records without revalidating the MVP sync contract. Do not run MAINTENANCE-001 SQL as a shortcut. This plan authorizes none of these operations.

## 5. Recovery decision tree

~~~text
START — future separately approved maintenance task
 |
 +-- Re-read current container, publication, slot, sender, and WAL state
 |     |
 |     +-- Identity/state differs from approved preflight?
 |     |      +-- STOP. No mutation; reconcile and publish a new task.
 |     |
 |     +-- WAL limit unbounded, policy undecided, or headroom unsafe?
 |            +-- STOP. No service stop and no database mutation.
 |
 +-- Stop only the existing PowerSync service (exact approved command)
 |     |
 |     +-- Stop fails, wrong container, or service still running?
 |     |      +-- STOP. Do not force-kill or stop another service.
 |     |
 |     +-- Verify same slot exists, valid, inactive; no sender remains
 |            |
 |            +-- Slot missing, active, invalidated, or WAL unsafe?
 |            |      +-- STOP. No slot repair/recreation.
 |            |
 |            +-- Slot safely retained and inactive
 |
 +-- Apply one transaction using the approved table allowlist
 |     |
 |     +-- Transaction fails or verification raises an exception?
 |     |      +-- Verify read-only state; do not retry or issue alternate SQL.
 |     |      +-- If outcome ambiguous, STOP and request a new plan.
 |     |
 |     +-- Transaction commits; verify exact metadata and membership
 |            |
 |            +-- Mismatch? Keep PowerSync stopped; no further mutation.
 |            +-- Exact allowlist verified
 |
 +-- Start the same existing PowerSync service container
       |
       +-- Start would create/recreate, fails, or identity changes?
       |      +-- STOP. Do not restart again or recreate anything.
       |
       +-- Bounded read-only verification of same slot and sender
              |
              +-- Slot does not resume, becomes invalid, or wrong sender?
              |      +-- STOP. No slot drop/recreate, config edits, or full resync.
              |
              +-- Same slot active, expected sender streaming, publication
                     exact, and authenticated sync checks pass: PASS
~~~

### Recovery principles

- Failed preflight means no mutation; failed quiescence means no publication mutation.
- Do not drop a retained slot merely because it is inactive during maintenance.
- A failed transaction must not trigger improvised SQL or a second attempt.
- A failed restart must not trigger container recreation, slot deletion/recreation, or guessed config changes.
- If the slot is invalidated or cannot resume, preserve evidence and stop. Fresh-slot/full-resync recovery is a separate consequential operation requiring a new plan and explicit Lucas approval.
- A running container alone is not success: verify the same slot, sender, publication, and authenticated sync behavior.

## 6. Explicit prohibitions

This document authorizes no commands or side effects:
- no PostgreSQL setting change, restart, or config edit;
- no PowerSync stop/start/restart;
- no publication create/drop/alter;
- no slot drop, recreation, invalidation, advancement, or manipulation;
- no role, grant, table, schema, or database changes;
- no image pull/build, package install, or container recreation;
- no API, JWKS, token, or SDK request;
- no reading/printing secrets, credentials, tokens, application rows, or payloads;
- no local repository edits, Git mutations, CI, or deployment.

## 7. Required result for the future executable task

The later task must report:
1. Lucas approval reference and exact task revision.
2. Fresh starting branch/commit and working-tree status if repository work is involved.
3. PostgreSQL/PowerSync container IDs, image references, state, health, and restart counts.
4. Effective WAL-retention setting, slot WAL status, safe WAL headroom, and available disk headroom.
5. Publication metadata and exact membership before/after.
6. Slot metadata and sender state before/during/after.
7. Exact stop/start commands, outputs, exit codes, and confirmation the same PowerSync container was retained.
8. Transaction output and independent read-only verification.
9. Authenticated sync acceptance/rejection checks relevant to the MVP.
10. Failures, skipped steps, unexpected side effects, and recovery gates.
11. Confirmation no secret/application payload was read or printed and no slot was dropped/recreated.

## 8. Current next action

The next executable task is handoff/LLP-PHASEC-C1-ISSUER-INVESTIGATION-002.md, a read-only investigation of A–D. Claude may run it under the standing authorization for non-dangerous read-only work.

After that, GPT will assess evidence and recommend the supported path; request Lucas's decision only for a real architectural/commercial/operational trade-off; establish the authenticated sync contract and table allowlist; obtain Lucas's WAL decision and publish a separate config task if approved; then publish an executable publication-maintenance task after every gate in Section 3 passes.

**Do not execute this document. It is a deferred plan, not an approval.**
