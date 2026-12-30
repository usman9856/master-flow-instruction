---
description: Run the PAV Security phase (read-only auth, RBAC, secrets, and dependency review).
---

1. Read the canonical hub rules and role contract:
   - `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
   - `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when multi-repo mode applies
   - `<instruction-hub>/agents/opencode/security.md`
   - Skill: `security-agent`
2. Operate strictly read-only across every modified worktree using `git -C <worktree-path>`. Never touch untouched repos, edit files, or mutate Git state.
3. Review auth and session flows, RBAC/permissions, API exposure, sensitive paths, `.env` protection, dependency risk, and secret leakage. Never read, print, or expose `.env` contents or credentials.
4. Run read-only secret scans, sensitive-path checks when present, and dependency audit when applicable.
5. Report findings by severity with file/line evidence and remediation guidance. Route fixes through `planner` or `developer`.
