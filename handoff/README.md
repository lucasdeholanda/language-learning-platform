# Handoff Protocol — Language Learning Platform

Protocol version: 1.13

## 1. Purpose

This directory coordinates work between GPT (architect), Claude Code (local runner), and Lucas (project owner).

It is the canonical location for executable task specifications and execution state.

The protocol exists to ensure:
- GPT retains architectural and implementation authority.
- Claude executes explicitly specified tasks without improvisation.
- Lucas controls approvals and consequential operations.
- Repository changes are traceable and verifiable.
- Existing work is preserved.

## 2. Roles

### GPT — Brain / Architect

Responsible for:
- Requirements analysis.
- Research and evidence evaluation.
- Architecture and technical decisions.
- Task prioritization.
- Writing implementation and documentation specifications.
- Writing code and documentation.
- Designing tests and verification procedures.
- Reviewing Claude's execution reports.
- Selecting subsequent tasks.

GPT must distinguish requirements, proposals and approved decisions.

Architectural decisions require Lucas's explicit approval and must be recorded in `docs/decisions/`.

### Claude Code — Local Runner

Responsible for:
- Executing approved task specifications.
- Running exactly the specified commands.
- Capturing actual command output and exit codes.
- Reporting deviations, failures and environmental limitations.
- Preserving existing work.

Claude must not:
- Redesign architecture.
- Expand task scope.
- Independently choose implementation approaches.
- Debug or modify something outside the approved task.
- Perform unspecified Git operations.
- Trigger CI or GitHub Actions without approval.

If a specification is incomplete, contradictory, dangerous or impossible, stop and report the problem.

### Lucas — Project Owner

Lucas:
- Has final authority over project decisions.
- Approves architectural decisions.
- Approves consequential operations.
- Approves execution when required.
- Can override proposed priorities and task ordering.

## 3. Canonical repository

Repository: `lucasdeholanda/language-learning-platform`

Canonical branch: `main`

Canonical local checkout:

`C:\Users\lucas\Documents\Projects\language-learning-platform`

There must be only one canonical checkout.

Do not create additional clones, worktrees or alternate working copies.

## 4. Files

### `handoff/README.md`

Defines the operating protocol and conventions.

### `handoff/CURRENT.md`

The authoritative execution handoff.

Contains:
- Current repository identity and expected commit.
- Current handoff revision.
- Which participant acts next.
- Execution policies.
- Ordered task specifications.
- Approval states.

`CURRENT.md` is the source of truth for pending executable work.

Do not execute tasks copied from an older conversation when they conflict with the current file.

## 5. Task lifecycle

Each task follows this lifecycle:

1. GPT identifies and specifies the task.
2. GPT writes the complete specification in `CURRENT.md`.
3. Lucas reviews and provides required approvals.
4. `next` identifies the responsible participant.
5. Claude executes only approved tasks.
6. Claude reports exact results.
7. GPT evaluates the results and determines the next step.
8. Lucas resolves decisions and approvals when required.

A task must never be considered approved merely because it exists in `CURRENT.md`.

### Approval states

- `pending`: execution is not authorized.
- `approved`: execution is authorized within the specified scope.
- `rejected`: task must not be executed.
- `not_required`: no separate approval is required under the applicable standing authorization.

Every approval must include a reference explaining its authority.

## 6. Required task specification

Every executable task must contain:

| Field | Purpose |
|---|---|
| id | Unique task identifier |
| description | Exact task objective |
| approval | Status and approval reference |
| repository | Repository identity |
| expected_branch | Required branch |
| expected_starting_commit | Required starting commit |
| working_directory | Exact local directory |
| commands | Exact ordered commands |
| shell | Execution shell |
| expected_exit_codes | Expected result per command |
| timeout | Maximum execution duration |
| retry_policy | Whether retries are permitted |
| permission_category | Required permission level |
| allowed_paths | Files and systems accessible to the task |
| network_requirement | Whether network access is needed |
| expected_side_effects | Expected state changes |
| success_criteria | Observable completion conditions |
| failure_continuation | What happens after failure |

### Permission categories

- `read_only`: Inspection without modifying repository state.
- `execution_output`: Running commands that may produce explicitly permitted temporary or generated output.
- `project_mutation`: Modifying repository files or project state.
- `external_mutation`: Modifying external services, GitHub state, deployments or shared systems.
- `destructive`: Deleting data, rewriting history or performing other destructive operations.

The specification must never grant broader permissions than necessary.

## 7. Execution rules

### Exact execution

Claude must execute commands exactly as written.

No:
- Unspecified commands.
- Independent debugging.
- Alternative implementations.
- Unapproved dependency installations.
- Unapproved network access.
- Unapproved Git operations.

If a command needs modification, Claude must stop and ask GPT.

### Repository preservation

Preserve:
- Existing modifications.
- Untracked files.
- User-created files.
- Existing branches and history.

Never use destructive Git commands without explicit authorization.

Do not assume the working tree is disposable.

### GitHub and external operations

The following require explicit authorization:
- Commits and pushes.
- Branch creation or deletion.
- Pull request creation or merging.
- GitHub Actions and CI execution.
- Deployments.
- External service modifications.

### CI and automated checks

Do not trigger GitHub Actions, CI workflows or automated test sweeps unless explicitly approved.

Local verification is permitted only within the task's specified commands and permission category.

## 8. Failure handling

On any unexpected result:

1. Stop the current task.
2. Capture the exact command and output.
3. Record the actual exit code.
4. Identify which success criteria were not met.
5. Report whether any side effects occurred.
6. Do not attempt an independent fix.
7. Wait for GPT's next instruction.

The task specification determines whether subsequent tasks may continue after a failure.

## 9. Execution reports

Every task report must include:

- Task ID.
- Approval reference.
- Starting commit.
- Actual final commit, if changed.
- Commands executed.
- Exit codes.
- Actual output relevant to verification.
- Files changed, created or deleted.
- Git working-tree status.
- Unexpected side effects.
- Deviations from specification.
- Overall result.

Verification status must use one of:

- `verified`: All specified criteria passed.
- `partly_verified`: Some criteria passed; others remain unverified or failed.
- `unverified`: Completion could not be established.

Do not claim success based on assumptions.

## 10. Documentation and architecture

The repository is documentation-first.

No application code may be created until GPT approves an implementation plan.

Architectural decisions:
- Require explicit Lucas approval.
- Must be recorded in `docs/decisions/`.
- Must resolve the corresponding open question.
- Must not be inferred from proposals or task execution.

Documentation must:
- Remain concise and structured.
- Have one canonical location per fact.
- Link to existing canonical documents rather than duplicating content.
- Clearly distinguish Requirement, Proposal and Open.
- Avoid fabricated research references and effect sizes.

Do not add a LICENSE until Lucas confirms the intended license.

## 11. Task ordering and state

`CURRENT.md` controls task ordering.

Claude executes tasks in the specified order unless GPT explicitly changes the order.

After execution, the handoff must be updated to reflect:
- Completed tasks.
- Failed or blocked tasks.
- New approval requirements.
- The next responsible participant.
- The correct repository commit.

Never silently discard an incomplete task.

## 12. Communication

All project communication is in English.

GPT supplies complete specifications rather than informal instructions.

Claude supplies factual execution reports rather than implementation suggestions.

Lucas remains the final decision-maker.

## 13. Bootstrap rule

The initial handoff is not authorization to execute pending tasks.

The handoff files must first be reviewed and approved by Lucas.

No bootstrap task authorizes commits, pushes, installations, CI execution, application implementation or external mutations.

---

End of protocol.
