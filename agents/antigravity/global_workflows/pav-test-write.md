---
description: Run the PAV Blind Test-Writer phase (write tests from plan and contracts only).
---

1. Read ONLY the canonical hub rules, role contract, plan, and repo test/contract docs:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\test-writer.md`
   - Approved plan (`D:\master-flow-instruction\.active-tasks\<task-slug>\PLAN.md` or `.agent/PLAN.md`)
   - Relevant `docs/ai/` (`api-and-data.md`, `permissions-and-routing.md`, `testing-and-delivery.md`)
   - Skills: `test-writer-agent`, `test-driven-development`, and `react-testing-best-practices` (`D:\master-flow-instruction\skills\`)
2. **Blind-isolation rule:** Do NOT read, inspect, or depend on the developer's new application code or diff.
3. Cover happy-path workflow, validation/empty/boundary states, API loading and 4xx/5xx errors, and role/permission gates. Use accessible queries (`getByRole`, `getByLabelText`), `userEvent`, boundary-only network mocking, and strict `===`/`!==`.
4. Write ONLY `*.test.*`, `*.spec.*`, and `tests/**` inside the assigned task worktree. Never edit application code, configs, `.env`, or plans.
