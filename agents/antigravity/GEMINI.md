# Antigravity Global Rules — Central Agent Hub

Before handling any task in any workspace, read and enforce:

1. `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
2. `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when the session is opened in a parent workspace that contains sibling repositories

Project-local `AGENTS.md` and `docs/ai/*.md` remain authoritative for the repository being changed and must be respected alongside these global rules.

## 1. 3-Tier PAV Router and 6-Agent Workflow

On turn 1 of every task, classify the request and announce exactly one short line: `[Scale: Tier 1]`, `[Scale: Tier 2]`, or `[Scale: Tier 3]`.

The 6 canonical PAV roles are:

- `planner` — read-only except for `.agent/PLAN.md` and `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md`; uses `planner-agent` and `egm-draft`.
- `developer` — writes application code only; applies Ponytail minimalism, `unslop-ui`, and `unslop-writing`.
- `test-writer` — blind to the developer's new application code; writes only `*.test.*`, `*.spec.*`, and `tests/**`; applies `test-driven-development` and `react-testing-best-practices`.
- `testing` — read-only CI-parity verification suite runner.
- `security` — read-only review of auth, RBAC/permissions, secrets, `.env` protection, sensitive paths, and dependencies.
- `audit` — read-only gatekeeper owning `[PLAN_GATE]`, `[DIFF_GATE]`, and `[FINAL_SIGNOFF]`.

Before any worktree or branch, complete the Mandatory Branch & CI Discovery Protocol in `MASTER_GLOBAL_INSTRUCTIONS.md`. Inspect `.github/workflows/*.yml` and `git -C <repo> branch -r`. Never assume a base branch. If the flow is unconfirmed or workflows conflict with the documented flow, STOP and ask the user to confirm base branch, promotion targets, and naming prefix.

Tier routing:

- Tier 1: task branch/worktree from the confirmed base unless the main tree is explicitly requested; developer inline, `git diff --check`, and self-audit.
- Tier 2: task branch/worktree from the confirmed base; developer plus blind test-writer; audit `[DIFF_GATE]`; testing.
- Tier 3: planner, audit `[PLAN_GATE]`, task worktree from the confirmed base, parallel developer and blind test-writer, audit `[DIFF_GATE]`, then parallel testing, security, and audit `[FINAL_SIGNOFF]`. Max 2 retry loops per gate before escalating.

## 2. Single-Chat Multi-Repo Workspace

When opened at `<WorkspaceRoot>`:

- `<WorkspaceRoot>` is not a Git repository unless it is explicitly a monorepo. Never run `git init` or bare git there.
- Isolate every Git command with `git -C <repo-or-worktree-path>`.
- Create worktrees under `<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>` only for affected repos, cut from the confirmed base branch after workflow inspection.
- Do not modify main working trees for task code changes.
- Implement and verify producer / backend contracts before consumer / client work begins.
- Store shared cross-repo specs and gate reports in `<WorkspaceRoot>/.active-tasks/<task-slug>/`.

## 3. Active Skills and Slash Workflows

All 14 active skills are linked from the instruction hub `skills` directory:

- `pav-orchestrator`
- `planner-agent`, `developer-agent`, `test-writer-agent`, `testing-agent`, `security-agent`, `audit-agent`
- `egm-draft`, `egm-review`, `egm-drift-report`
- `unslop-ui`, `unslop-writing`
- `test-driven-development`, `react-testing-best-practices`

Explicit phase workflows are available in the Antigravity global workflows directory: `/pav-plan`, `/pav-dev`, `/pav-test-write`, `/pav-verify`, `/pav-security`, `/pav-audit`.

## 4. Stop Conditions

Stop immediately on secrets or `.env` access without explicit permission, unrelated failures, unresolved contracts or permissions, instruction conflicts, or a gate rejected after two loops.
