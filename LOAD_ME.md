Central Agent Hub Bootstrap

Before handling work, Codex, Cursor, OpenCode, Claude Code, Antigravity, or any visiting agent must read MASTER_GLOBAL_INSTRUCTIONS.md in this hub and ensure its harness is wired to this hub root.
Read-Only Hub Policy: Once installed, treat this repository strictly as a read-only instruction and skill source. Never write PLAN.md, VERIFY_REPORT.md, HANDOVER.md, logs, or scratch files into this directory.

First-Time Setup Protocol (When Cloned from GitHub)

If you are an AI agent given this repository URL to configure a user's machine:

1. Detect Environment: Identify the operating system (Windows vs. macOS / Linux) and active harness (Codex, OpenCode, Cursor, or Antigravity).
2. Ask Two Setup Questions Before Running the Installer:
   • Parent Project Workspace: Ask if the user has a parent directory containing multiple projects that requires cross-repo access and a shared .active-tasks/ folder (for example D:\Projects or ~/work), or whether to configure single-repo access only.
   • Harness Scope: Ask whether to install only the current harness (pruning unused harness files from this local clone) or all four harnesses on this machine.
3. Run the Bootstrap Installer from the Repository Root:
   • Windows (PowerShell):powershell
   .\bootstrap.ps1 -Harness <codex|opencode|cursor|antigravity|all> [-WorkspaceRoot "<path>"] [-PruneOthers]
   Use code with caution.
   • macOS / Linux (Bash / Zsh):bash
   chmod +x ./bootstrap.sh
   ./bootstrap.sh --harness <codex|opencode|cursor|antigravity|all> [--workspace-root "<path>"] [--prune-others]
   Use code with caution.
4. Verify Wiring: Confirm that the active harness's global entry rules, the six roles (planner, developer, test-writer, testing, security, audit), and all fourteen active skills resolve cleanly.
   (To authorize a new parent project workspace later, re-run the bootstrap script with the updated -WorkspaceRoot / --workspace-root path.)

Precedence & Scope

Preserve project-local AGENTS.md and docs/ai/ guidance; they remain authoritative for the repository being changed. Do not modify project repositories unless the current task explicitly authorizes it.
