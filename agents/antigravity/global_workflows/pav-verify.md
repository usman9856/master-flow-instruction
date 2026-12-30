---
description: Run the PAV Testing phase (read-only CI-parity verification across modified worktrees).
---

1. Read the canonical hub rules and role contract:
   - `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
   - `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when multi-repo mode applies
   - `<instruction-hub>/agents/opencode/testing.md`
   - Skill: `testing-agent`
2. Operate strictly read-only across every modified worktree. Use `git -C <worktree-path>` and set the working directory to the target worktree.
3. Run CI-parity checks in each modified worktree: `git diff --check`, sensitive-path checks when present, secret scan, dependency audit when required, lint, typecheck, test, and build. Verify frontend build artifacts when present.
4. Capture raw failure logs and route failures back through `planner`, with at most 2 retry loops. Never edit files or expose secrets.
