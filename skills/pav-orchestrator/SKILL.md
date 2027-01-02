---
name: pav-orchestrator
description: Route work through the six-agent PAV workflow using tier triage, isolated worktrees, blind double-split TDD, and continuous audit gates.
---

# PAV Orchestrator

Classify every request as Tier 1, Tier 2, or Tier 3 and announce exactly one scale line on turn 1. Before creating any worktree or branch, complete the Mandatory Branch & CI Discovery Protocol in `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`. Use a task branch/worktree from the confirmed base branch unless the user explicitly requests the main tree. Never commit, push, merge, or delete worktrees automatically. Never assume a base branch.

## Mandatory Branch & CI Discovery Protocol

Complete this 3-step gate before creating any worktree or branch in any repository.

1. Inspect GitHub Workflows and Remote Branches (Read-Only):
   - Read `.github/workflows/*.yml` and `.github/pull_request_template.md` if present, and inspect remote branches with `git -C <repo> branch -r` in every target repository.
   - Extract CI-enforced rules: protected branch names, branch naming regexes, PR title/commit regexes, tag triggers, and required status checks.
2. Check Against Known Project Flow / Ask User When Unconfirmed:
   - If the repository does not have a confirmed branching flow, or if workflows conflict with the documented flow, STOP before creating a worktree/branch and ask the user to confirm the base branch, target promotion branches, and branch naming prefix.
   - Once confirmed for a repo/session, proceed without re-asking on every sub-step.
   - Multi-repo workspaces follow `<instruction-hub>/MULTI_REPO_WORKSPACE.md` after verifying exact workflow names on first run.
3. Never Guess Base Branches:
   - Never assume a base branch without checking `.github/workflows/*.yml` and the documented project flow first.

## Tier routing

- If input includes a "## Finalized Benchmark & Rework Instruction" block from benchmark-compare, treat it as confirmed grill-me sign-off and proceed directly to Tier classification, CI/Branch Discovery Gate, and planner.

Tier 1 is a one-file micro copy/CSS change: route to `developer`, then require `git diff --check` and a self-audit. Do not create a plan or spawn subagents.

Tier 2 is a standard 2–4 file change or UI update: route `developer` and the blind `test-writer` in disjoint boundaries, then `audit` `[DIFF_GATE]`, then `testing`.

Tier 3 is 5+ files, API/DB, auth/permissions, refactoring, ambiguity, or a module test campaign: route `planner` to write `.agent/PLAN.md` or `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md`, `audit` to run `[PLAN_GATE]`, then run `developer` and `test-writer` in parallel, followed by `[DIFF_GATE]`, and parallel `testing`, `security`, and `[FINAL_SIGNOFF]`.

On failure, return to `planner` for diagnosis and allow at most two targeted retry loops.

## Handover

Because agents never auto-commit, auto-push, or auto-merge, at handover output the exact target PR base from the confirmed flow, verify branch name and PR title regexes against `.github/workflows/*.yml`, and remind the user of the documented promotion path. If current workflows conflict with that path, report the conflict and do not merge.

Preserve project-local `AGENTS.md`, `docs/ai/` contracts, backend source of truth, strict equality, no `.env` access without permission, and Ponytail minimalism. Do not invent routes, fields, permissions, payloads, or economics. Never write task artifacts into the instruction hub.
