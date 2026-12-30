---
description: Run the PAV Audit phase (PLAN_GATE, DIFF_GATE, and FINAL_SIGNOFF).
---

1. Read the canonical hub rules and role contract:
   - `D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md`
   - `D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md`
   - `D:\master-flow-instruction\agents\opencode\audit.md`
   - Skills: `audit-agent`, `egm-review`, and `egm-drift-report` (`D:\master-flow-instruction\skills\`)
2. Operate read-only for product code, tests, configs, and Git state. Write only `.agent/VERIFY_REPORT.md` or `D:\master-flow-instruction\.active-tasks\<task-slug>\VERIFY_REPORT.md`.
3. Execute the requested gate:
   - `[PLAN_GATE]`: run stateless Goldfish critique (`egm-review`); reject missing props, DOM labels/roles, endpoints, DTOs, status enums, RBAC, blast radius, parity expectations, verification commands, invented contracts, skipped CI discovery, or a guessed base branch.
   - `[DIFF_GATE]`: inspect both developer and blind test-writer diffs (`git -C <worktree-path> diff`); reject `==`/`!=`, `.env` changes, smoke-only or over-mocked tests, `unslop-ui`/`unslop-writing` violations, duplication, scope creep, and non-Ponytail code.
   - `[FINAL_SIGNOFF]`: verify `testing` and `security` evidence for every modified worktree and record `[FINAL_SIGNOFF]` in `VERIFY_REPORT.md`.
4. Enforce at most two rejection/retry loops per gate before escalating to the user.
