---
description: Run the PAV Planner phase (read-only discovery and unified plan with EGM draft discipline).
---

1. Read the canonical hub rules and role contract:
   - `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
   - `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when multi-repo mode applies
   - `<instruction-hub>/agents/opencode/planner.md`
   - Skills: `planner-agent` and `egm-draft`
2. Read the target repository's `AGENTS.md` and relevant `docs/ai/*.md`. In multi-repo mode, inspect every sibling repository in scope in one pass, with the producer / backend repository as the source of truth.
3. Announce `[Scale: Tier 1|2|3]` on turn 1.
4. Complete the Mandatory Branch & CI Discovery Protocol. Inspect `.github/workflows/*.yml` and `git -C <repo> branch -r`. Determine exactly which repos are impacted and specify task slug, confirmed base branch, promotion targets, CI branch/title regexes, and worktree path `<WorkspaceRoot>/.worktrees/<repo>-<slug>`. Never assume a base branch.
5. Write the unified plan only to `<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md` and optional `.agent/PLAN.md` in affected worktrees. Mark unknown contract, status, or financial behavior as **Needs Confirmation**. Never edit application code, tests, or `.env` files.
