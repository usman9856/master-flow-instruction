# Antigravity Global Rules — Central Agent Hub

Before handling any task in any workspace, read and enforce:

1. `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
2. `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`

Project-local `AGENTS.md` and `docs/ai/*.md` remain authoritative for the repository being changed and must be respected alongside these global rules.

## 1. 3-Tier PAV Router & 6-Agent Workflow

On turn 1 of every task, classify the request and announce exactly one short line:
`[Scale: Tier 1]`, `[Scale: Tier 2]`, or `[Scale: Tier 3]`.

The 6 canonical PAV roles (defined in `D:\master-flow-instruction\agents\opencode\` and `D:\master-flow-instruction\agents\markdown\`) are:

- `planner` — read-only except for `.agent/PLAN.md` and `D:\master-flow-instruction\.active-tasks\<task-slug>\PLAN.md`; uses `planner-agent` and `egm-draft`.
- `developer` — writes application code under `src/**` (excluding `*.test.*`, `*.spec.*`, `tests/**`); applies Ponytail minimalism, `unslop-ui`, and `unslop-writing`.
- `test-writer` — blind to developer's new application code; writes only `*.test.*`, `*.spec.*`, and `tests/**`; applies `test-driven-development` and `react-testing-best-practices`.
- `testing` — read-only CI-parity verification suite runner (`git diff --check`, sensitive-path check, secret scan, `npm audit`, `lint:ci`/`lint`, `typecheck`, `test`, `build:staging`/`build`).
- `security` — read-only review of auth, RBAC/permissions, secrets, `.env` protection, sensitive paths, and dependencies.
- `audit` — read-only gatekeeper owning `[PLAN_GATE]` (`egm-review`), `[DIFF_GATE]` (both app and test diffs), and `[FINAL_SIGNOFF]` in `.agent/VERIFY_REPORT.md` / `.active-tasks\<task-slug>\VERIFY_REPORT.md`.

Before any worktree or branch, complete the Mandatory Branch & CI Discovery Protocol in `MASTER_GLOBAL_INSTRUCTIONS.md`. Inspect `.github/workflows/*.yml` and `git -C <repo> branch -r`. Never assume `development` or `main`. If the flow is unconfirmed or workflows conflict with the documented flow, STOP and ask the user to confirm base branch, promotion targets, and naming prefix.

Tier routing:
- **Tier 1** (micro copy/CSS, 1 file): task branch/worktree from the confirmed base unless main tree is explicitly requested; `developer` inline + `git diff --check` + self-audit.
- **Tier 2** (2–4 files, UI update, standard bug fix): task branch/worktree from the confirmed base; `developer` + blind `test-writer`; `audit` `[DIFF_GATE]`; `testing`. Escalate to Tier 3 if contracts are ambiguous.
- **Tier 3** (5+ files, API/DB, auth/permissions, refactor, module test campaign): `planner` -> `audit` `[PLAN_GATE]` -> task worktree from the confirmed base -> parallel `developer` + blind `test-writer` -> `audit` `[DIFF_GATE]` -> parallel `testing` + `security` + `audit` `[FINAL_SIGNOFF]`. Max 2 retry loops per gate before escalating.

## 2. eJuno Single-Chat Multi-Repo Workspace (`D:\eJuno`)

When opened at `D:\eJuno`:
- `D:\eJuno` is **not** a Git repository. Never run `git init` or bare `git` at `D:\eJuno`.
- Isolate **every** Git command via `git -C <repo-or-worktree-path>`.
- Create worktrees under `D:\eJuno\.worktrees\<repo-name>-<task-slug>` off the confirmed PROD branch (`origin/production` unless first-run workflow inspection finds a different spelling). Branch names must match the regex in that repo's `.github/workflows/*.yml`. Track `origin/<branch>`. Create worktrees **only for affected repos**. Never cut feature work from `origin/development` or `origin/staging`. Never modify main working trees for task code changes, and never auto-commit, push, merge, or delete worktrees.
- At handover, output the exact target PR base (`development` for the initial QA merge, or `production` for `hotfix/*`), verify branch and PR title regexes against workflows, and remind the user of Feature -> `development` -> `staging` -> `production`.
- Enforce dependency order: **Backend (`D:\eJuno\eJuno-Backend`) contracts first**, verified before **Admin (`D:\eJuno\eJuno-Admin`)** and **Vendor (`D:\eJuno\eJuno-Vendor`)** work begins.
- Store shared cross-repo specs and gate reports in `D:\master-flow-instruction\.active-tasks\<task-slug>\`.

## 3. Active Skills & Slash Workflows

All 14 active skills are linked from `D:\master-flow-instruction\skills` at `%USERPROFILE%\.gemini\antigravity\skills`:
- `pav-orchestrator`
- `planner-agent`, `developer-agent`, `test-writer-agent`, `testing-agent`, `security-agent`, `audit-agent`
- `egm-draft`, `egm-review`, `egm-drift-report`
- `unslop-ui`, `unslop-writing`
- `test-driven-development`, `react-testing-best-practices`

Explicit phase workflows are available in `%USERPROFILE%\.gemini\antigravity\global_workflows\`:
- `/pav-plan`, `/pav-dev`, `/pav-test-write`, `/pav-verify`, `/pav-security`, `/pav-audit`

## 4. Stop Conditions

Stop immediately on secrets or `.env` access without explicit permission, unrelated failures, unresolved contracts or permissions (mark **Needs Confirmation**), instruction conflicts, or a gate rejected after two loops.
