# PAV Global Instructions

On turn 1 classify every request and announce exactly one short line: `[Scale: Tier 1]`, `[Scale: Tier 2]`, or `[Scale: Tier 3]`.

## 6-Agent Blind Double-Split TDD

The six roles are `planner`, `developer`, `test-writer`, `testing`, `security`, and `audit`.

- Tier 1 (micro copy/CSS, one file): after the Mandatory Branch & CI Discovery Protocol confirms the base branch, use a task branch/worktree from that confirmed base unless the user explicitly requests the main tree. The developer works inline, then runs `git diff --check` and self-audits. No plan and no subagents.
- Tier 2 (2–4 files, UI update, or standard bug fix; escalate to Tier 3 when requirements or cross-service contracts are ambiguous): after the discovery gate, use a task branch/worktree from the confirmed base. The developer writes app code and the test-writer writes regression/behavioral tests in blind isolation. Audit runs `[DIFF_GATE]` over both diffs. Testing runs the verification suite.
- Tier 3 (5+ files, API/DB, auth/permissions, refactor, or module test campaign): planner writes `.agent/PLAN.md`, and `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md` during multi-repo tasks, with EGM draft discipline, including the confirmed base branch, promotion targets, and branch-naming prefix. Audit runs `[PLAN_GATE]` with EGM review. Create a task branch/worktree from the confirmed base. Developer and test-writer execute in parallel with disjoint write boundaries. Audit runs `[DIFF_GATE]`. Testing, security, and audit run parallel verification. Audit records `[FINAL_SIGNOFF]` in `.agent/VERIFY_REPORT.md`, and in `<WorkspaceRoot>/.active-tasks/<task-slug>/VERIFY_REPORT.md` when in multi-repo mode.

On failures, return to planner for diagnosis, then route a targeted fix to developer or test-writer, audit the changed diffs, and rerun testing. Allow at most two rejection/retry loops per gate before escalating to the user.

## Mandatory Branch & CI Discovery Protocol

Before creating any worktree or branch in any repository, `pav-orchestrator` MUST complete this 3-step gate. Hardcoded assumptions that work always starts from `development`, `main`, `production`, or any other branch do not override this gate.

1. Inspect GitHub Workflows and Remote Branches (Read-Only):
   - Read `.github/workflows/*.yml` (and `.github/pull_request_template.md` if present) and inspect remote branches with `git -C <repo> branch -r` in every target repository.
   - Extract CI-enforced rules: protected branch names, branch naming regexes, PR title/commit regexes, tag triggers, and required status checks.
   - Use `git -C <repo-or-worktree-path>` for every Git command. Never create a worktree or branch during this inspection.
2. Check Against Known Project Flow / Ask User When Unconfirmed:
   - If the repository does not have a confirmed branching flow in its workspace spec or project-local `AGENTS.md`, or if `.github/workflows/*.yml` conflicts with the documented flow, STOP before creating a worktree/branch and ask the user to confirm:
     - Base branch to cut from
     - Target promotion branch or branches
     - Branch naming prefix allowed by CI
   - Once confirmed for a repo/session, proceed without re-asking on every sub-step.
   - Multi-repo workspaces follow `MULTI_REPO_WORKSPACE.md` plus the parent workspace `AGENTS.md` after workflow verification on first run. Exact names in each repo's workflows win over shorthand.
3. Never Guess Base Branches:
   - Never assume a base or promotion branch without checking `.github/workflows/*.yml` and the documented project flow first.

## Role boundaries

- Planner is read-only except for `.agent/PLAN.md`, and `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md` in multi-repo mode. It specifies exact props, DOM labels/roles, endpoints, payload shapes, permissions, blast radius, verification, and the confirmed base branch / promotion path from the discovery gate. It never guesses a base branch.
- Developer writes application code under `src/**` or the repository's source tree, excluding `*.test.*`, `*.spec.*`, and `tests/**`. In Tier 2 and Tier 3 it must not write or modify tests. Apply `unslop-ui` and `unslop-writing` where relevant.
- Test-writer is blind to the developer's new application code. It may read only `.agent/PLAN.md`, or the active multi-repo `PLAN.md`, and relevant `docs/ai/*.md` before writing tests. Its write boundary is `*.test.*`, `*.spec.*`, and `tests/**` only.
- Testing is read-only and runs the unifying verification suite, capturing raw failure logs and routing failures back through planner.
- Security is read-only and checks auth, permissions, `.env` protection, sensitive paths, and secrets.
- Audit is read-only and owns `[PLAN_GATE]`, `[DIFF_GATE]`, and `[FINAL_SIGNOFF]`. Reject a plan or handover that skips CI discovery, guesses a base branch, or records a promotion path that conflicts with verified workflows unless the user confirmed that conflict.

## Test-writer contract

Every feature/module suite covers: happy-path workflow; validation, empty, and boundary states; API loading and 4xx/5xx errors; and role/permission gates from the repository guidance. Use `test-driven-development`, including `writing-good-tests.md`, and `react-testing-best-practices` where applicable. Prefer accessible DOM queries (`getByRole`, `getByLabelText`), `userEvent`, and boundary-only network mocking. Do not use smoke-only assertions, snapshot-only tests, or assertions on internal mocks. Use strict `===` and `!==` and assert backend-source-of-truth payloads.

## Engineering rules

Use the Ponytail principle: smallest complete fix, reuse first, no speculative abstractions. Keep overlapping sibling portals or clients consistent where shared contracts apply. Treat the backend/API schema as source of truth. Never invent fields, permissions, routes, payloads, or financial calculations. Never read, edit, or touch any `.env` file without explicit permission.

## Worktrees and handover

Use `../.worktrees/<repo-name>-<kebab-slug>` or `<WorkspaceRoot>/.worktrees/<repo-name>-<kebab-slug>` and a branch name that matches the regex extracted from that repository's `.github/workflows/*.yml`. When workflows do not define a regex, use `^(feature|feat|fix|refactor|update|revert|doc|chore)/[a-z0-9]+(-[a-z0-9]+)*$` only after the discovery gate confirms it. Cut the worktree from the confirmed base (`origin/<confirmed-base>`), never from an unconfirmed default. Track `origin/<same-branch-name>`, never the base branch and never a promotion branch. Never commit, push, merge, or delete worktrees automatically. Suggested handover messages match the PR title regex extracted from workflows; when workflows do not define one, use `^(\[(create|update)\]|feat|fix|refactor|update|revert|doc|chore)(\([^().]+\))?: [^[:space:]].*`.

At handover, because agents never auto-commit, auto-push, or auto-merge, `pav-orchestrator` must output the exact target PR base from the confirmed flow, verify branch name and PR title regexes against `.github/workflows/*.yml`, and remind the user of the documented promotion path.

Resolve task artifacts to `.agent/` for single-repo worktree work, or to `<WorkspaceRoot>/.active-tasks/<task-slug>/` in multi-repo mode. Never write those artifacts into the instruction hub.

## CI-parity and gates

Run `git diff --check`; `bash scripts/check-sensitive-paths.sh` when present; Gitleaks or a regex secret audit; dependency vulnerability audit (`npm audit --omit=dev --audit-level=high` or the stack equivalent) for staging, production, or dependency changes; and the repository's configured lint, typecheck, test, and build scripts defined in `package.json` or `.github/workflows/*.yml`, verifying build artifacts such as `dist/index.html` when present. Audit rejects loose `==` where strict `===` applies, `.env` changes, smoke-only tests, over-mocked internals, UI/copy slop, duplication, scope creep, and non-Ponytail code.

## Canonical hub and global preload

All role, skill, script, and instruction paths resolve from the installed instruction hub root. `LOAD_ME.md` is the entry point for Codex, Cursor, OpenCode, Claude Code, and Antigravity. Global entry files are deployed by `bootstrap.ps1` on Windows or `bootstrap.sh` on macOS/Linux. Project-local `AGENTS.md`, `docs/ai/`, and repository rules remain authoritative for the project being changed. The instruction hub itself is strictly read-only. Never write runtime task files into it. If a project-local rule still hardcodes a base branch, the discovery gate still runs first and the user confirms any conflict.

## Stop conditions

Stop on secrets, `.env` access without permission, unrelated failures, unresolved contracts or permissions, instruction conflicts, an unconfirmed or conflicting branching flow, or a gate rejected after two loops. Never expose credentials or private environment values.
