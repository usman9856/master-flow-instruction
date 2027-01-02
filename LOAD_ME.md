# First-Time Agent Setup Protocol

When this repository is cloned from GitHub, the agent must:

1. Detect the operating system (Windows, macOS, or Linux) and the active harness (Codex, OpenCode, Cursor, or Antigravity).
2. Ask the user these two questions before running the installer:
   1. Parent project workspace path, optional. Ask whether a parent folder contains sibling repositories and should receive a shared task folder plus cross-repo access, or whether setup should stay single-repo only. Example parent folders: `Projects` or `~/work`.
   2. Harness scope. Ask whether to install only the current harness, using `--prune-others` / `-PruneOthers`, or to install all four harnesses.
3. Run the bootstrap installer from the repository root:
   - Windows PowerShell: `.\bootstrap.ps1 -Harness <codex|opencode|cursor|antigravity|all> [-WorkspaceRoot "<path>"] [-PruneOthers]`
   - macOS or Linux: `chmod +x ./bootstrap.sh` then `./bootstrap.sh --harness <codex|opencode|cursor|antigravity|all> [--workspace-root "<path>"] [--prune-others]`
4. Verify that the active harness global rules, the six roles (`planner`, `developer`, `test-writer`, `testing`, `security`, `audit`), and all sixteen active skills resolve cleanly.
   - benchmark-compare: On-demand rework & visualization studio comparing UI/flows against real-world benchmarks (via agent-reach) before handing off to PAV.
   - agent-reach: Live multi-platform web research and link retrieval for benchmark-compare.

To authorize a new parent workspace later, re-run the bootstrap script with the updated `-WorkspaceRoot` / `--workspace-root` path.

# Read-Only Hub Policy

Once installed, treat this repository strictly as a read-only instruction and skill source. Never write `PLAN.md`, `VERIFY_REPORT.md`, `HANDOVER.md`, logs, or scratch files into this directory.

Before handling work, Codex, Cursor, OpenCode, Claude Code, Antigravity, or any visiting agent must read `MASTER_GLOBAL_INSTRUCTIONS.md` in this hub and ensure its harness is wired to this hub root.

# Precedence and scope

Preserve project-local `AGENTS.md` and `docs/ai/` guidance. They remain authoritative for the repository being changed. Do not modify project repositories unless the current task explicitly authorizes it. Task artifacts belong in `.agent/` for single-repo work, or in `<WorkspaceRoot>/.active-tasks/<task-slug>/` for multi-repo work. They never belong in this instruction hub.
