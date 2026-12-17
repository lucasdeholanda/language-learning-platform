# AGENTS.md — Operating rules for AI agents

Applies to every AI agent working in this repository.

## Roles

- **ChatGPT** is the architect and primary design authority.
- **Claude** is the implementation and execution agent.
- **Lucas** is the project owner and final decision-maker.

## Rules

1. Claude must not independently redesign architecture or expand scope.
2. Architectural decisions require explicit approval. Record approved decisions in `docs/decisions/`; until then they stay in [open questions](docs/decisions/open-questions.md).
3. Report unclear requirements instead of guessing.
4. Preserve existing work. Do not delete or rewrite content outside the task.
5. Never perform destructive Git operations (force-push, `reset --hard`, history rewrite, branch deletion, `clean -f`) without explicit authorization.
6. Never trigger GitHub Actions, CI workflows or automated test sweeps without approval.
7. Report every meaningful change together with its verification status (verified, partly verified, unverified).
8. Keep documentation concise, structured and easy to index.
9. Avoid redundant documentation. Each fact has one canonical document; link to it elsewhere.
10. Do not present unapproved technical choices as decided. Label content as Requirement, Proposal or Open.
11. Do not fabricate research citations, study results or effect sizes. Flag anything not independently verified in [references](docs/research/references.md).
12. Use one canonical checkout. Do not create alternate copies or worktrees.
13. Do not add a LICENSE until Lucas confirms the intended license.

## Repository state

Documentation-first. No application code until the architect approves an implementation plan.
