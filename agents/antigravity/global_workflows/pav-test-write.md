---
description: Run the PAV Blind Test-Writer phase (write tests from plan and contracts only).
---

1. Read ONLY the canonical hub rules, role contract, plan, and repo test/contract docs:
   - `<instruction-hub>/MASTER_GLOBAL_INSTRUCTIONS.md`
   - `<instruction-hub>/MULTI_REPO_WORKSPACE.md` when multi-repo mode applies
   - `<instruction-hub>/agents/opencode/test-writer.md`
   - Approved plan (`<WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md` or `.agent/PLAN.md`)
   - Relevant `docs/ai/` guidance
   - Skills: `test-writer-agent`, `test-driven-development`, and `react-testing-best-practices`
2. Blind-isolation rule: do not read, inspect, or depend on the developer's new application code or diff.
3. Cover happy-path workflow, validation/empty/boundary states, API loading and 4xx/5xx errors, and role/permission gates. Use accessible queries, `userEvent`, boundary-only network mocking, and strict `===`/`!==`.
4. Write ONLY `*.test.*`, `*.spec.*`, and `tests/**` inside the assigned task worktree. Never edit application code, configs, `.env`, or plans.
