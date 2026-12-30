Single-Chat Multi-Repo Workspace

This spec defines Single-Chat Multi-Repo Mode when an agent is launched inside a parent project workspace (<WorkspaceRoot>) containing multiple sibling repositories. It supplements MASTER_GLOBAL_INSTRUCTIONS.md. Parent-workspace AGENTS.md, repository-local AGENTS.md, and docs/ai/_.md remain authoritative for each repository being changed.
On first run, read <WorkspaceRoot>/AGENTS.md (if present) and verify exact branch names in each affected repo's .github/workflows/_.yml (and .github/pull_request_template.md if present) and with git -C <repo> branch -r. Workflow spellings win over shorthand such as PROD, Dev, or Staging.

1. Repository Map & Dependency Order

1. Discover Canonical Repositories: Read <WorkspaceRoot>/AGENTS.md or inspect immediate child Git repositories under <WorkspaceRoot>. Ignore backup copies (\*- Copy), unrelated feature clones, and .worktrees/ unless the user explicitly names them.
1. Dependency Order (Backend / Core Contracts -> Dependent Clients):
   • Producer / Backend / Shared Schema Repos: Single source of truth for API routes, request/response DTOs, status enums, RBAC rules, and persistence behavior. Always implemented and verified first when a contract changes.
   • Consumer / Frontend / Portal Repos: Consume the verified producer contract and preserve cross-client parity where product behavior overlaps.
1. Contract Discipline: Never invent routes, fields, DTOs, status enums, permissions, or financial behavior. Mark unknown contract or status behavior as Needs Confirmation.
1. Non-Git Parent Rule: <WorkspaceRoot> itself is not a Git repository unless explicitly configured as a monorepo. Never run git init at <WorkspaceRoot> and never create a .git directory, branch, commit, or config there.
1. Shared Worktree Root: <WorkspaceRoot>/.worktrees/.

1. Branching & Promotion Flow

1. Check Workspace & CI Rules First: Check <WorkspaceRoot>/AGENTS.md and each target repo's .github/workflows/\*.yml before creating any worktree or branch.
1. Detect Conflicts: If .github/workflows/\*.yml conflicts with the workspace's documented promotion flow (for example PR head restrictions between feature, development, staging, production, or main), STOP before creating a worktree/branch and ask the user to confirm:
   • Base branch to cut from (e.g., origin/production or origin/main)
   • Target PR base and promotion path
   • Allowed branch naming prefix
1. Handover Reminder: Because agents never auto-commit, auto-push, or auto-merge, output the exact target PR base, verify branch name and PR title regexes against .github/workflows/\*.yml, and note any CI promotion constraint in the handover summary.

1. Per-Repo Git Worktree Isolation

• Explicit -C Target: Every git command MUST target the specific repository or worktree using git -C <repo-or-worktree-path>. Never rely on the current directory for Git operations, and never run bare git from <WorkspaceRoot>.
• Protect Main Working Trees: Never modify the main working trees of <WorkspaceRoot>/<repo-name> for task code changes.
• Impacted-Repo Isolation: Before any code edit, pav-orchestrator completes the Mandatory Branch & CI Discovery Protocol, determines exactly which repos are impacted, and creates a matching task worktree and branch inside each affected repo only. Untouched repos receive no worktree, no branch, and no commits.
For each affected repo:

1. Branch name: Must match the regex extracted from that repo's .github/workflows/_.yml (default fallback only when workflows define none: ^(feature|feat|fix|refactor|update|revert|doc|chore)/[a-z0-9]+(-[a-z0-9]+)_$). Use a shared kebab-case task slug across impacted repos, e.g., feat/<task-slug>.
2. Worktree path: <WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>.
3. Base branch: Cut from the confirmed base (origin/<confirmed-base>), never from an unconfirmed default:bash
   git -C "<WorkspaceRoot>/<repo-name>" fetch origin <confirmed-base>
   git -C "<WorkspaceRoot>/<repo-name>" worktree add -b "<branch>" \
    "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" "origin/<confirmed-base>"
   Use code with caution.
4. Upstream tracking: Configure tracking to origin/<branch> without pushing:bash
   git -C "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" config branch.<branch>.remote origin
   git -C "<WorkspaceRoot>/.worktrees/<repo-name>-<task-slug>" config branch.<branch>.merge refs/heads/<branch>
   Use code with caution.
5. No Auto-Git Actions: Never automatically commit, push, merge, rebase, or delete worktrees.

Shared Cross-Repo Task Folder

Keep unified cross-repo specs, plans, and gate artifacts inside your parent project workspace (never inside the read-only instruction hub):
text
<WorkspaceRoot>/.active-tasks/<task-slug>/
Use code with caution.
Typical files:
• PLAN.md — canonical unified cross-repo plan.
• VERIFY_REPORT.md — consolidated gate and verification evidence.
• HANDOVER.md — optional consolidated handover notes.
Each affected worktree may also hold .agent/PLAN.md and .agent/VERIFY_REPORT.md, while main repository working trees under <WorkspaceRoot>/<repo-name> remain untouched.

4. End-to-End Single-Chat Execution Pipeline

Phase 1 — Unified Discovery & Spec (planner + audit [PLAN_GATE])

1. planner inspects all relevant repositories under <WorkspaceRoot> in one pass (read-only), including .github/workflows/\*.yml and remote branches, and writes a unified cross-repo spec to <WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md (and optional .agent/PLAN.md copies in affected worktrees).
2. The unified spec defines: task slug, tier, impacted repos/worktrees/branches; confirmed base branch, promotion targets, branch/PR regexes, and any workflow conflicts; exact producer endpoints, methods, DTOs, status enums, RBAC rules, and error states; consumer UI labels, roles, routes, and parity expectations; blast radius; and verification commands.
3. audit runs [PLAN_GATE] using the stateless egm-review Goldfish check. Plans that invent contracts, skip CI discovery, or guess a base branch are rejected (max two loops before escalation).
4. Once approved, pav-orchestrator creates worktrees/branches in affected repos only.

Phase 2 — Sequential Contract Wave (Producer First, Then Parallel Consumers)

• Wave 2A — Producer / Backend (when contract or backend code changes): 1. In the producer worktree: developer implements approved backend code while blind test-writer writes tests (_.test._, _.spec._, tests/\*\*) in blind isolation with disjoint write boundaries. 2. audit runs [DIFF_GATE] over both diffs. 3. testing + security verify the producer worktree before consumer implementation starts.
• Wave 2B — Consumer / Frontend Repos (in parallel once producer contract is verified, or immediately if producer is read-only): 1. Run developer + blind test-writer in parallel across each impacted consumer worktree with disjoint write boundaries. 2. audit runs [DIFF_GATE] across all consumer diffs and test diffs, checking unslop-ui, unslop-writing, cross-client parity, boundary-only mocking, and source-of-truth payload assertions.

Phase 3 — Unified Verification & Handover (testing + security + audit [FINAL_SIGNOFF])

1. Run testing, security, and audit in parallel across every modified worktree using that repo's CI-parity commands (git diff --check, sensitive-path check, secret scan, dependency audit when applicable, lint, typecheck, test, and build).
2. audit records [FINAL_SIGNOFF] in <WorkspaceRoot>/.active-tasks/<task-slug>/VERIFY_REPORT.md (and .agent/VERIFY_REPORT.md in modified worktrees).
3. Output one consolidated handover summary covering each modified repo (worktree path, branch, upstream tracking, confirmed base, target PR base, changed files/tests, CI-parity check results, security/audit status, CI-compliant commit/PR message, promotion path, and any CI workflow conflict) plus an explicit list of untouched repos.

4. Safety and Stop Conditions

• Never create or use a .git repository at <WorkspaceRoot> unless it is explicitly a monorepo.
• Never run a git command without git -C <repo-or-worktree-path>.
• Never modify main repo working trees for task changes, and never write runtime task artifacts into the read-only instruction hub.
• Never read, edit, or touch any .env file without explicit permission; never expose credentials or secrets.
• Stop on secrets, unauthorized .env access, unresolved contracts or permissions, unrelated failures, instruction conflicts, an unconfirmed or conflicting branching flow, or a gate rejected after two loops.
