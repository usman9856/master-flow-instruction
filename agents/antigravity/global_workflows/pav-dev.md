---
description: Run the PAV Developer phase (Ponytail application implementation, no test edits).
---

1. Read the canonical hub rules and role contract:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\developer.md`
   - Skills: `developer-agent`, `unslop-ui`, and `unslop-writing` (`D:\master-flow-instruction\skills\`)
2. Read the approved plan (`D:\master-flow-instruction\.active-tasks\<task-slug>\PLAN.md` or `.agent/PLAN.md`) and the target repository's `AGENTS.md` and `docs/ai/*.md`.
3. Work only inside the assigned task worktree (`D:\eJuno\.worktrees\<repo>-<slug>`), using `git -C <worktree-path>` for Git inspection. Implement Backend contracts first before Admin/Vendor.
4. Apply the Ponytail principle: smallest complete fix, reuse first, no speculative abstractions. Apply `unslop-ui` for UI work and `unslop-writing` for prose.
5. Write only approved application files under `src/**` (or Backend `api/`, `routes.ts`, `middleware/`, `utils/`, `types/`). Never edit `*.test.*`, `*.spec.*`, `tests/**`, `.env`, plans, or reports, and never commit/push/merge.
