---
description: Run the PAV Developer phase (Ponytail application implementation, no test edits).
---

1. Read the canonical hub rules and role contract:
   - `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
   - `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when multi-repo mode applies
   - `<instruction-hub>/agents/opencode/developer.md`
   - Skills: `developer-agent`, `unslop-ui`, and `unslop-writing`
2. Read the approved plan (`<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md` or `.agent/PLAN.md`) and the target repository's `AGENTS.md` and `docs/ai/*.md`.
3. Work only inside the assigned task worktree, using `git -C <worktree-path>` for Git inspection. Implement producer contracts before consumer work.
4. Apply the Ponytail principle: smallest complete fix, reuse first, no speculative abstractions. Apply `unslop-ui` for UI work and `unslop-writing` for prose.
5. Write only approved application files named in the plan. Never edit `*.test.*`, `*.spec.*`, `tests/**`, `.env`, plans, or reports, and never commit, push, or merge.
