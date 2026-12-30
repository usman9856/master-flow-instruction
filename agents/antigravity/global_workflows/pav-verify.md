---
description: Run the PAV Testing phase (read-only CI-parity verification across modified worktrees).
---

1. Read the canonical hub rules and role contract:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\testing.md`
   - Skill: `testing-agent` (`D:\master-flow-instruction\skills\`)
2. Operate strictly read-only across **every modified worktree** (never touch untouched repos or main working trees). Use `git -C <worktree-path>` and set the working directory to the target worktree.
3. Run CI-parity checks in each modified worktree:
   - `git -C <worktree> diff --check`
   - `bash scripts/check-sensitive-paths.sh` (when present)
   - Gitleaks v8.30.1 or regex secret audit
   - `npm audit --omit=dev --audit-level=high` (for staging/production/dependency changes)
   - `npm run lint:ci` (fallback `npm run lint`)
   - `npm run typecheck` (when defined)
   - `npm test` / `npm run test:ci`
   - `npm run build:staging` (or `npm run build` for Backend; verify `dist/index.html` for frontends; `build:production` for production)
4. Capture raw failure logs and route failures back through `planner` (max 2 retry loops). Never edit files or expose secrets.
