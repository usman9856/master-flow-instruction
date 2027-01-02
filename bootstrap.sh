#!/usr/bin/env bash
set -euo pipefail

HARNESS="all"
WORKSPACE_ROOT=""
PRUNE_OTHERS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --harness)
      HARNESS="${2:-}"
      shift 2
      ;;
    --workspace-root)
      WORKSPACE_ROOT="${2:-}"
      shift 2
      ;;
    --prune-others)
      PRUNE_OTHERS=1
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

case "$HARNESS" in
  codex|opencode|cursor|antigravity|all) ;;
  *)
    echo "Harness must be codex, opencode, cursor, antigravity, or all." >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HUB="$SCRIPT_DIR"
USER_ROOT="${HOME}"
ROLES=(planner developer test-writer testing security audit)
SKILLS=(
  pav-orchestrator planner-agent developer-agent test-writer-agent
  testing-agent security-agent audit-agent egm-draft egm-review
  egm-drift-report unslop-ui unslop-writing test-driven-development
  react-testing-best-practices agent-reach
)
WORKFLOWS=(pav-plan.md pav-dev.md pav-test-write.md pav-verify.md pav-security.md pav-audit.md)

selected() {
  [[ "$HARNESS" == "all" || "$HARNESS" == "$1" ]]
}

external_target() {
  case "$1" in
    egm-draft) echo "$HUB/external/elephant-goldfish-model/skills/egm-draft" ;;
    egm-review) echo "$HUB/external/elephant-goldfish-model/skills/egm-review" ;;
    egm-drift-report) echo "$HUB/external/elephant-goldfish-model/skills/egm-drift-report" ;;
    unslop-ui) echo "$HUB/external/unslop-ui/skills/unslop-ui" ;;
    unslop-writing) echo "$HUB/external/unslop-writing" ;;
    test-driven-development) echo "$HUB/external/superpowers/skills/test-driven-development" ;;
    react-testing-best-practices) echo "$HUB/external/react-skills/skills/react-testing-best-practices" ;;
    agent-reach) echo "$HUB/external/agent-reach" ;;
    *) echo "" ;;
  esac
}

ensure_link() {
  local link="$1"
  local target="$2"
  mkdir -p "$(dirname "$link")"
  if [[ -L "$link" || -e "$link" ]]; then
    rm -rf "$link"
  fi
  ln -sfn "$target" "$link"
}

expand_text() {
  local text="$1"
  local cursor_home="$USER_ROOT/.cursor"
  local multi_line
  local multi_block
  if [[ -n "$WORKSPACE_ROOT" ]]; then
    multi_line="- \`$HUB/MULTI_REPO_WORKSPACE.md\` when the session is a multi-repo parent workspace"
    multi_block=$'## Multi-repo workspace\n\nWhen opened at a parent workspace that contains sibling repositories, follow the multi-repo workspace spec. Use git -C for every Git command. Create worktrees only for affected repos under the parent .worktrees folder, cut from the base branch confirmed by workflow discovery. Store shared specs and gate reports in the parent task folder.'
    text="${text//<WorkspaceRoot>/$WORKSPACE_ROOT}"
    text="${text//\{\{WORKSPACE_ROOT\}\}/$WORKSPACE_ROOT}"
  else
    multi_line="- \`$HUB/MULTI_REPO_WORKSPACE.md\` only after a parent workspace is configured with --workspace-root"
    multi_block=$'## Multi-repo workspace\n\nSingle-repo sessions keep task artifacts in .agent/. Configure a parent workspace with --workspace-root before using shared multi-repo task artifacts.'
  fi
  text="${text//\{\{HUB_PATH\}\}/$HUB}"
  text="${text//\{\{CURSOR_HOME\}\}/$cursor_home}"
  text="${text//\{\{MULTI_REPO_INSTRUCTION_LINE\}\}/$multi_line}"
  text="${text//\{\{MULTI_REPO_WORKSPACE_BLOCK\}\}/$multi_block}"
  text="${text//<instruction-hub>/$HUB}"
  printf '%s' "$text"
}

write_hydrated() {
  local source="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  local text
  text="$(cat "$source")"
  expand_text "$text" > "$dest"
}

copy_hydrated() {
  local source_dir="$1"
  local dest_dir="$2"
  local pattern="$3"
  if [[ -L "$dest_dir" ]]; then
    rm -f "$dest_dir"
  fi
  mkdir -p "$dest_dir"
  local file
  for file in "$source_dir"/$pattern; do
    [[ -f "$file" ]] || continue
    write_hydrated "$file" "$dest_dir/$(basename "$file")"
  done
}

mkdir -p "$HUB/skills"
for skill in "${SKILLS[@]}"; do
  target="$(external_target "$skill")"
  if [[ -n "$target" ]]; then
    if [[ ! -f "$target/SKILL.md" ]]; then
      echo "External skill is missing SKILL.md: $target" >&2
      exit 1
    fi
    ensure_link "$HUB/skills/$skill" "$target"
  elif [[ ! -f "$HUB/skills/$skill/SKILL.md" ]]; then
    echo "Local skill is missing SKILL.md: $HUB/skills/$skill" >&2
    exit 1
  fi
done

if [[ -n "$WORKSPACE_ROOT" ]]; then
  mkdir -p "$WORKSPACE_ROOT/.active-tasks"
  if [[ ! -f "$WORKSPACE_ROOT/.active-tasks/.gitignore" ]]; then
    printf '*\n!.gitignore\n' > "$WORKSPACE_ROOT/.active-tasks/.gitignore"
  fi
  if [[ ! -f "$WORKSPACE_ROOT/AGENTS.md" ]]; then
    cat > "$WORKSPACE_ROOT/AGENTS.md" <<EOF
# Parent workspace

Shared cross-repo task artifacts live in \`$WORKSPACE_ROOT/.active-tasks/<task-slug>/\`.
Read \`$HUB/MULTI_REPO_WORKSPACE.md\` for multi-repo single-chat rules.
Before creating any branch or worktree, inspect each child repository's \`.github/workflows/*.yml\` and remote branches.
The instruction hub is read-only. Do not write plans, reports, or logs into it.
EOF
  fi
fi

mkdir -p "$USER_ROOT/.agents/skills"
for skill in "${SKILLS[@]}"; do
  ensure_link "$USER_ROOT/.agents/skills/$skill" "$HUB/skills/$skill"
done

if selected codex; then
  copy_hydrated "$HUB/agents/codex" "$USER_ROOT/.codex/agents" "*.toml"
  write_hydrated "$HUB/MASTER_GLOBAL_INSTRUCTIONS.md" "$USER_ROOT/.codex/AGENTS.md"
  config="$USER_ROOT/.codex/config.toml"
  touch "$config"
  if ! grep -q '^\[agents\]' "$config"; then
    printf '\n[agents]\nmax_threads = 6\nmax_depth = 1\n' >> "$config"
  fi
fi

if selected opencode; then
  mkdir -p "$USER_ROOT/.config/opencode/agents"
  if [[ -L "$USER_ROOT/.config/opencode/agents" ]]; then
    rm -f "$USER_ROOT/.config/opencode/agents"
    mkdir -p "$USER_ROOT/.config/opencode/agents"
  fi
  copy_hydrated "$HUB/agents/opencode" "$USER_ROOT/.config/opencode/agents" "*.md"
  write_hydrated "$HUB/MASTER_GLOBAL_INSTRUCTIONS.md" "$USER_ROOT/.config/opencode/AGENTS.md"
  python3 - "$HUB" "$WORKSPACE_ROOT" "$USER_ROOT/.config/opencode/opencode.json" <<'PY'
import json, os, sys
hub, workspace, path = sys.argv[1], sys.argv[2], sys.argv[3]
data = {}
if os.path.exists(path):
    with open(path, encoding="utf-8") as fh:
        data = json.load(fh)
data.setdefault("$schema", "https://opencode.ai/config.json")
data["instructions"] = [
    f"{hub}/MASTER_GLOBAL_INSTRUCTIONS.md",
    f"{hub}/MULTI_REPO_WORKSPACE.md",
]
kept = []
for item in data.get("permissions", []):
    if not (item.get("action") == "external_directory" and item.get("effect") == "allow"):
        kept.append(item)
allows = [
    {"action": "external_directory", "resource": f"{hub}/*", "effect": "allow"},
    {"action": "external_directory", "resource": f"{hub}/**", "effect": "allow"},
]
if workspace:
    allows.extend([
        {"action": "external_directory", "resource": f"{workspace}/*", "effect": "allow"},
        {"action": "external_directory", "resource": f"{workspace}/**", "effect": "allow"},
    ])
data["permissions"] = kept + allows
with open(path, "w", encoding="utf-8") as fh:
    json.dump(data, fh, indent=2)
    fh.write("\n")
PY
fi

if selected cursor; then
  mkdir -p "$USER_ROOT/.cursor/agents" "$USER_ROOT/.cursor/rules"
  if [[ -L "$USER_ROOT/.cursor/agents" ]]; then
    rm -f "$USER_ROOT/.cursor/agents"
    mkdir -p "$USER_ROOT/.cursor/agents"
  fi
  copy_hydrated "$HUB/agents/cursor" "$USER_ROOT/.cursor/agents" "*.md"
  ensure_link "$USER_ROOT/.cursor/skills" "$HUB/skills"
  write_hydrated "$HUB/templates/AGENTS.md" "$USER_ROOT/.cursor/AGENTS.md"
  write_hydrated "$HUB/templates/00-master-flow.mdc" "$USER_ROOT/.cursor/rules/00-master-flow.mdc"
fi

if selected antigravity; then
  mkdir -p "$USER_ROOT/.gemini/antigravity/global_workflows"
  write_hydrated "$HUB/agents/antigravity/GEMINI.md" "$USER_ROOT/.gemini/GEMINI.md"
  for wf in "${WORKFLOWS[@]}"; do
    write_hydrated "$HUB/agents/antigravity/global_workflows/$wf" "$USER_ROOT/.gemini/antigravity/global_workflows/$wf"
  done
  ensure_link "$USER_ROOT/.gemini/antigravity/skills" "$HUB/skills"
fi

if [[ "$HARNESS" == "all" ]]; then
  copy_hydrated "$HUB/agents/markdown" "$USER_ROOT/.claude/agents" "*.md"
  write_hydrated "$HUB/MASTER_GLOBAL_INSTRUCTIONS.md" "$USER_ROOT/.claude/CLAUDE.md"
fi

if [[ "$PRUNE_OTHERS" -eq 1 && "$HARNESS" != "all" ]]; then
  for name in codex opencode cursor antigravity; do
    [[ "$name" == "$HARNESS" ]] && continue
    case "$name" in
      codex) rm -rf "$HUB/agents/codex" ;;
      opencode) rm -rf "$HUB/agents/opencode" "$HUB/opencode.json" ;;
      cursor) rm -rf "$HUB/agents/cursor" "$HUB/templates/00-master-flow.mdc" ;;
      antigravity) rm -rf "$HUB/agents/antigravity" ;;
    esac
  done
fi

fail=0
for skill in "${SKILLS[@]}"; do
  [[ -f "$HUB/skills/$skill/SKILL.md" ]] || { echo "Unresolved hub skill: $skill"; fail=1; }
  [[ -f "$USER_ROOT/.agents/skills/$skill/SKILL.md" ]] || { echo "Unresolved shared skill: $skill"; fail=1; }
done
if selected codex; then
  for role in "${ROLES[@]}"; do
    [[ -f "$USER_ROOT/.codex/agents/$role.toml" ]] || { echo "Missing Codex role: $role"; fail=1; }
  done
  [[ -f "$USER_ROOT/.codex/AGENTS.md" ]] || { echo "Missing Codex AGENTS.md"; fail=1; }
fi
if selected opencode; then
  for role in "${ROLES[@]}"; do
    [[ -f "$USER_ROOT/.config/opencode/agents/$role.md" ]] || { echo "Missing OpenCode role: $role"; fail=1; }
  done
  [[ -f "$USER_ROOT/.config/opencode/AGENTS.md" ]] || { echo "Missing OpenCode AGENTS.md"; fail=1; }
  [[ -f "$USER_ROOT/.config/opencode/opencode.json" ]] || { echo "Missing OpenCode config"; fail=1; }
fi
if selected cursor; then
  for role in "${ROLES[@]}"; do
    [[ -f "$USER_ROOT/.cursor/agents/$role.md" ]] || { echo "Missing Cursor role: $role"; fail=1; }
  done
  for skill in "${SKILLS[@]}"; do
    [[ -f "$USER_ROOT/.cursor/skills/$skill/SKILL.md" ]] || { echo "Unresolved Cursor skill: $skill"; fail=1; }
  done
  [[ -f "$USER_ROOT/.cursor/rules/00-master-flow.mdc" ]] || { echo "Missing Cursor global rule"; fail=1; }
  [[ -f "$USER_ROOT/.cursor/AGENTS.md" ]] || { echo "Missing Cursor AGENTS.md"; fail=1; }
fi
if selected antigravity; then
  [[ -f "$USER_ROOT/.gemini/GEMINI.md" ]] || { echo "Missing Antigravity GEMINI.md"; fail=1; }
  for wf in "${WORKFLOWS[@]}"; do
    [[ -f "$USER_ROOT/.gemini/antigravity/global_workflows/$wf" ]] || { echo "Missing Antigravity workflow: $wf"; fail=1; }
  done
  for skill in "${SKILLS[@]}"; do
    [[ -f "$USER_ROOT/.gemini/antigravity/skills/$skill/SKILL.md" ]] || { echo "Unresolved Antigravity skill: $skill"; fail=1; }
  done
fi

if [[ "$fail" -ne 0 ]]; then
  echo "Bootstrap verification failed." >&2
  exit 1
fi

echo "Hub: $HUB"
echo "Harness: $HARNESS"
echo "Roles: ${ROLES[*]}"
echo "Skills: ${#SKILLS[@]}"
echo "Bootstrap verification passed."
