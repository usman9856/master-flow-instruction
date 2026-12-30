# Single-Chat Multi-Repo Workspace

This spec defines Single-Chat Multi-Repo Mode when an agent is launched inside a parent project workspace (`<WorkspaceRoot>`) that contains sibling repositories. It supplements `MASTER_GLOBAL_INSTRUCTIONS.md`. Parent-workspace `AGENTS.md`, repository-local `AGENTS.md`, and `docs/ai/*.md` remain authoritative for each repository being changed.

On first run, read `<WorkspaceRoot>/AGENTS.md` if present. Verify exact branch names in each affected repo's `.github/workflows/*.yml` and `.github/pull_request_template.md` if present, and with `git -C <repo> branch -r`. Workflow spellings win over shorthand.

## 1. Repository map and dependency order

1. Discover canonical repositories. Read `<WorkspaceRoot>/AGENTS.md` or inspect immediate child Git repositories under `<WorkspaceRoot>`. Ignore backup copies, unrelated feature clones, and `.worktrees/` unless the user explicitly names them.
2. Dependency order is producer first, then consumers.
   - Producer / Backend / shared schema repos are the single source of truth for API routes, request/response DTOs, status enums, RBAC rules, and persistence behavior. Implement and verify them first when a contract changes.
   - Consumer / frontend / portal repos consume the verified producer contract and preserve cross-client parity where product behavior overlaps.
3. Contract discipline: never invent routes, fields, DTOs, status enums, permissions, or financial behavior. Mark unknown contract or status behavior as Needs Confirmation.
4. Non-Git parent rule: `<WorkspaceRoot>` itself is not a Git repository unless explicitly configured as a monorepo. Never run `git init` at `<WorkspaceRoot>` and never create a `.git` directory, branch, commit, or config there.
5. Shared worktree root: `<WorkspaceRoot>/.worktrees/`.

## 2. Branching and promotion flow

1. Check workspace and CI rules first. Read `<WorkspaceRoot>/AGENTS.md` and each target repo's `.github/workflows/*.yml` before creating any worktree or branch.
2. Detect conflicts. If workflows conflict with the workspace's documented promotion flow, STOP before creating a worktree/branch and ask the user to confirm:
   - Base branch to cut from
   - Target PR base and promotion path
   - Allowed branch naming prefix
3. A generic promotion example is only a prompt for discovery. Agents must confirm the actual path against each repository's workflows. Do not treat any one project's branch names as universal law.
4. Handover reminder: because agents never auto-commit, auto-push, or auto-merge, output the exact target PR base, verify branch name and PR title regexes against `.github/workflows/*.yml`, and note any CI promotion constraint in the handover summary.

## 3. Per-repo Git worktree isolation

- Every git command MUST target the specific repository or worktree with `git -C <repo-or-worktree-path>`. Never rely on the current directory, and never run bare git from `<WorkspaceRoot>`.
- Never modify the main working trees of `<WorkspaceRoot>/<repo-name>` for task code changes.
- Before any code edit, `pav-orchestrator` completes the Mandatory Branch & CI Discovery Protocol, determines exactly which repos are impacted, and creates a matching task worktree and branch inside each affected repo only. Untouched repos receive no worktree, no branch, and no commits.

For each affected repo:

1. Branch name must match the regex extracted from that repo's `.github/workflows/*.yml`. Use a shared kebab-case task slug across impacted repos.
2. Worktree path: `<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>`.
3. Base branch: cut from the confirmed base (`origin/<confirmed-base>`), never from an unconfirmed default.

```bash
git -C "<WorkspaceRoot>/<repo-name>" fetch origin <confirmed-base>
git -C "<WorkspaceRoot>/<repo-name>" worktree add -b "<branch>" "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" "origin/<confirmed-base>"
```

4. Upstream tracking: configure tracking to `origin/<branch>` without pushing.

```bash
git -C "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" config branch.<branch>.remote origin
git -C "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" config branch.<branch>.merge refs/heads/<branch>
```

5. Never automatically commit, push, merge, rebase, or delete worktrees.

## 4. Shared cross-repo task folder

Keep unified cross-repo specs, plans, and gate artifacts inside the parent project workspace. Never write them into the read-only instruction hub.

`<WorkspaceRoot>/.active-tasks/<task-slug>/`

Typical files:

- `PLAN.md` — canonical unified cross-repo plan.
- `VERIFY_REPORT.md` — consolidated gate and verification evidence.
- `HANDOVER.md` — optional consolidated handover notes.

Each affected worktree may also hold `.agent/PLAN.md` and `.agent/VERIFY_REPORT.md`. Main repository working trees under `<WorkspaceRoot>/<repo-name>` remain untouched.

## 5. End-to-end single-chat execution pipeline

### Phase 1 — Unified discovery and spec

1. `planner` inspects all relevant repositories under `<WorkspaceRoot>` in one pass, including workflows and remote branches, and writes a unified cross-repo spec to `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md`. Optional `.agent/PLAN.md` copies may live in affected worktrees.
2. The unified spec defines task slug, tier, impacted repos/worktrees/branches, confirmed base branch, promotion targets, branch/PR regexes, workflow conflicts, exact producer endpoints, methods, DTOs, status enums, RBAC rules, error states, consumer UI labels, roles, routes, parity expectations, blast radius, and verification commands.
3. `audit` runs `[PLAN_GATE]` using the stateless `egm-review` Goldfish check. Plans that invent contracts, skip CI discovery, or guess a base branch are rejected, with at most two loops before escalation.
4. Once approved, `pav-orchestrator` creates worktrees and branches in affected repos only.

### Phase 2 — Sequential contract wave

- Wave 2A, producer: when contract or backend code changes, developer implements approved backend code while blind test-writer writes tests in the producer worktree. Audit runs `[DIFF_GATE]`. Testing and security verify the producer worktree before consumer implementation starts.
- Wave 2B, consumers: once the producer contract is verified, or immediately if the producer is read-only, run developer and blind test-writer in parallel across each impacted consumer worktree. Audit runs `[DIFF_GATE]` across consumer diffs and test diffs, checking `unslop-ui`, `unslop-writing`, cross-client parity, boundary-only mocking, and source-of-truth payload assertions.

### Phase 3 — Unified verification and handover

1. Run testing, security, and audit in parallel across every modified worktree using that repo's CI-parity commands.
2. Audit records `[FINAL_SIGNOFF]` in `<WorkspaceRoot>/.active-tasks/<task-slug>/VERIFY_REPORT.md` and `.agent/VERIFY_REPORT.md` in modified worktrees.
3. Output one consolidated handover summary covering each modified repo, plus an explicit list of untouched repos.

## 6. Safety and stop conditions

- Never create or use a `.git` repository at `<WorkspaceRoot>` unless it is explicitly a monorepo.
- Never run a git command without `git -C <repo-or-worktree-path>`.
- Never modify main repo working trees for task changes, and never write runtime task artifacts into the read-only instruction hub.
- Never read, edit, or touch any `.env` file without explicit permission. Never expose credentials or secrets.
- Stop on secrets, unauthorized `.env` access, unresolved contracts or permissions, unrelated failures, instruction conflicts, an unconfirmed or conflicting branching flow, or a gate rejected after two loops.
