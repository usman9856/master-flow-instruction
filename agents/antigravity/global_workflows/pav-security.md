---
description: Run the PAV Security phase (read-only auth, RBAC, secrets, and dependency review).
---

1. Read the canonical hub rules and role contract:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\security.md`
   - Skill: `security-agent` (`D:\master-flow-instruction\skills\`)
2. Operate strictly read-only across every modified worktree using `git -C <worktree-path>`. Never touch untouched repos, edit files, or mutate Git state.
3. Review auth and session flows, RBAC/permissions, API exposure, sensitive paths, `.env` protection, dependency risk, and secret leakage. Never read, print, or expose `.env` contents or credentials.
4. Run read-only secret scans (Gitleaks v8.30.1 or regex audit), `bash scripts/check-sensitive-paths.sh` (when present), and `npm audit --omit=dev --audit-level=high` (when applicable).
5. Report findings by severity with file/line evidence and remediation guidance; route fixes through `planner`/`developer`.
