---
description: Run the PAV Planner phase (read-only discovery and unified plan with EGM draft discipline).
---

1. Read the canonical hub rules and role contract:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\planner.md`
   - Skills: `planner-agent` and `egm-draft` (`D:\master-flow-instruction\skills\`)
2. Read the target repository's `AGENTS.md` and relevant `docs/ai/*.md`. When opened at `D:\eJuno`, inspect `eJuno-Backend`, `eJuno-Admin`, and `eJuno-Vendor` in one pass with Backend as the single source of truth.
3. Announce `[Scale: Tier 1|2|3]` on turn 1.
4. Complete the Mandatory Branch & CI Discovery Protocol. Inspect `.github/workflows/*.yml` and `git -C <repo> branch -r`. Determine exactly which repos are impacted and specify task slug, confirmed base branch, promotion targets, CI branch/title regexes, and worktree path (`D:\eJuno\.worktrees\<repo>-<slug>`). Never assume `development` or `main`. For eJuno, cut feature/fix work from `origin/production` unless first-run inspection finds a different PROD spelling.
5. Write the unified plan only to `D:\master-flow-instruction\.active-tasks\<task-slug>\PLAN.md` (and optional `.agent/PLAN.md` in affected worktrees). Mark unknown contract/status/financial behavior as **Needs Confirmation**. Never edit application code, tests, or `.env` files.
