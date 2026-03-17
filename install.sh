#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────────
# Apeiron Skills Installer
#
# Two modes:
#   ./install.sh --user-setup   — One-time per machine (skills, hooks, CLAUDE.md)
#   ./install.sh --repo-setup   — Per repo (symlinks, CLAUDE.md, mcp, memory)
#
# Requires: apeiron.config.yaml in this directory (copy from .example.yaml)
# ─────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/apeiron.config.yaml"

# ── Helpers ──────────────────────────────────────────────────────────

die()  { echo "ERROR: $1" >&2; exit 1; }
info() { echo "  → $1"; }
ok()   { echo "  ✓ $1"; }
warn() { echo "  ⚠ $1"; }

# Simple YAML reader — handles "key: value" lines (no nested structures)
yaml_get() {
  local key="$1" file="$2"
  grep "^${key}:" "$file" 2>/dev/null | sed "s/^${key}:[[:space:]]*//" | sed 's/^"//' | sed 's/"$//' | sed "s/^'//" | sed "s/'$//"
}

# ── Prerequisite Checks ───────────────────────────────────────────────

check_prerequisites() {
  local missing=()

  command -v git &>/dev/null   || missing+=("git")
  command -v claude &>/dev/null || missing+=("claude (Claude Code CLI — npm install -g @anthropic-ai/claude-code)")
  command -v bun &>/dev/null   || missing+=("bun (curl -fsSL https://bun.sh/install | bash)")
  command -v node &>/dev/null  || missing+=("node (Node.js 18+ — required for GitNexus hooks)")

  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "Missing prerequisites:"
    for dep in "${missing[@]}"; do
      echo "  ✗ $dep"
    done
    die "Install the missing dependencies and try again."
  fi
}

# ── Load Config ──────────────────────────────────────────────────────

load_config() {
  [[ -f "$CONFIG" ]] || die "apeiron.config.yaml not found. Copy apeiron.config.example.yaml and fill in your values."

  VAULT_PATH="$(yaml_get vault_path "$CONFIG")"
  USERNAME="$(yaml_get username "$CONFIG")"
  VAULT_REMOTE="$(yaml_get vault_remote "$CONFIG")"

  # Expand ~ in vault_path
  VAULT_PATH="${VAULT_PATH/#\~/$HOME}"

  [[ -n "$VAULT_PATH" ]] || die "vault_path is required in apeiron.config.yaml"
  [[ -n "$USERNAME" ]]   || die "username is required in apeiron.config.yaml"
}

# ── User Setup ───────────────────────────────────────────────────────

user_setup() {
  echo "═══ Apeiron User Setup ═══"
  echo ""

  # 1. Symlink skills to ~/.claude/skills/
  echo "1/5  Symlinking skills..."
  mkdir -p "$HOME/.claude/skills"

  for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name="$(basename "$skill_dir")"
    target="$HOME/.claude/skills/$skill_name"

    if [[ -L "$target" ]]; then
      rm "$target"
      ln -s "$skill_dir" "$target"
      ok "$skill_name (updated symlink)"
    elif [[ -d "$target" ]]; then
      warn "$skill_name — real directory exists at $target, skipping (move/remove it first)"
    else
      ln -s "$skill_dir" "$target"
      ok "$skill_name"
    fi
  done

  # 2. Copy hooks
  echo ""
  echo "2/5  Installing hooks..."
  mkdir -p "$HOME/.claude/hooks"

  for hook_dir in "$SCRIPT_DIR"/hooks/*/; do
    hook_name="$(basename "$hook_dir")"
    target="$HOME/.claude/hooks/$hook_name"

    if [[ -d "$target" ]]; then
      # Update existing files
      cp -r "$hook_dir"* "$target/"
      ok "$hook_name (updated)"
    else
      cp -r "$hook_dir" "$target"
      ok "$hook_name"
    fi
  done

  # 3. Generate ~/.claude/CLAUDE.md
  echo ""
  echo "3/5  Generating ~/.claude/CLAUDE.md..."

  local template="$SCRIPT_DIR/templates/global-claude-md.md"
  local target="$HOME/.claude/CLAUDE.md"

  if [[ -f "$target" ]]; then
    cp "$target" "${target}.bak"
    warn "Existing CLAUDE.md backed up to CLAUDE.md.bak"
  fi

  sed "s|{{VAULT_PATH}}|${VAULT_PATH}|g" "$template" > "$target"
  ok "Generated with vault_path=$VAULT_PATH"

  # 4. Install Ars Contexta plugin (if not already installed)
  echo ""
  echo "4/5  Checking Ars Contexta plugin..."

  if [[ -d "$HOME/.claude/plugins/cache/agenticnotetaking" ]]; then
    ok "Already installed"
  else
    info "Installing arscontexta plugin..."
    if command -v claude &>/dev/null; then
      claude plugin install agenticnotetaking/arscontexta || warn "Plugin install failed — install manually: claude plugin install agenticnotetaking/arscontexta"
    else
      warn "claude CLI not found — install the plugin manually after installing Claude Code"
    fi
  fi

  # 5. Clone shared vault (optional)
  echo ""
  echo "5/5  Vault setup..."

  if [[ -d "$VAULT_PATH" ]]; then
    ok "Vault exists at $VAULT_PATH"
  elif [[ -n "$VAULT_REMOTE" ]]; then
    info "Cloning shared vault from $VAULT_REMOTE..."
    git clone "$VAULT_REMOTE" "$VAULT_PATH"
    ok "Cloned to $VAULT_PATH"
  else
    info "No vault found at $VAULT_PATH and no vault_remote configured."
    info "Create one in Obsidian, then run /setup in Claude Code to scaffold it."
  fi

  echo ""
  echo "═══ User setup complete ═══"
  echo ""
  echo "Next steps:"
  echo "  1. Open Obsidian → 'Open folder as vault' → select: $VAULT_PATH"
  echo "     ⚠  Do NOT run /setup in Claude Code — the shared vault is already scaffolded."
  echo "  2. Install marketplace skills (see README for list):"
  echo "     claude plugin install requirements-clarity"
  echo "     claude plugin install faion-business-analyst"
  echo "     ... (see README.md for full list)"
  echo "  3. cd into a Powerhouse repo and run: $SCRIPT_DIR/install.sh --repo-setup"
}

# ── Repo Setup ───────────────────────────────────────────────────────

repo_setup() {
  echo "═══ Apeiron Repo Setup ═══"
  echo ""

  # Must be run from inside a git repo
  git rev-parse --git-dir &>/dev/null || die "Not inside a git repository. cd into a repo first."

  local repo_root
  repo_root="$(git rev-parse --show-toplevel)"
  local repo_name
  repo_name="$(basename "$repo_root")"

  echo "Repo: $repo_name ($repo_root)"
  echo ""

  # 1. Symlink skills into .claude/skills/
  echo "1/6  Symlinking skills into repo..."
  mkdir -p "$repo_root/.claude/skills"

  for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name="$(basename "$skill_dir")"
    target="$repo_root/.claude/skills/$skill_name"

    if [[ -L "$target" ]]; then
      rm "$target"
    fi

    if [[ -d "$target" && ! -L "$target" ]]; then
      warn "$skill_name — real directory exists, skipping"
    else
      ln -s "$HOME/.claude/skills/$skill_name" "$target"
      ok "$skill_name"
    fi
  done

  # 2. Handle CLAUDE.md
  echo ""
  echo "2/6  Setting up CLAUDE.md..."

  local claude_md="$repo_root/CLAUDE.md"
  local powervetra_line='- **Powerhouse/Vetra development**: The `powervetra` skill is authoritative for all document model creation, editor development, MCP tool usage, GraphQL schemas, reducer implementation, drive operations, and app (drive editor) workflows. Consult it — do not duplicate its content here.'

  # Detection markers for existing Powerhouse content
  local markers=(
    "## Core Concepts"
    "## Understanding User Requests"
    "## CRITICAL: MCP Tool Usage Rules"
    "## Document Model Creation Workflow"
    "## Document editor creation flow"
    "## App (Drive Editor) Creation Flow"
    "## CRITICAL: Generated Files"
    "## Reducer Implementation"
    "## Document Model Structure"
    "## Available Document Model Operations"
    "## Best Practices & Design Principles"
    "## GraphQL Schema Guidelines"
    "## Working with Drives"
  )

  if [[ ! -f "$claude_md" ]]; then
    # Scenario 1: No CLAUDE.md — create from template
    sed "s/{{PROJECT_NAME}}/$repo_name/g" "$SCRIPT_DIR/templates/claude-md-template.md" > "$claude_md"
    ok "Created from template (Scenario 1: no existing file)"
  else
    # Count Powerhouse markers
    local marker_count=0
    for marker in "${markers[@]}"; do
      if grep -qF "$marker" "$claude_md"; then
        ((marker_count++))
      fi
    done

    if [[ $marker_count -ge 3 ]]; then
      # Scenario 2: Has Powerhouse content — warn user
      warn "Found $marker_count Powerhouse content markers in CLAUDE.md (Scenario 2)"
      warn "This CLAUDE.md has domain content that powervetra now owns."
      warn "Review and manually slim it — the powervetra skill replaces these sections."
      info "Tip: Back up with 'cp CLAUDE.md CLAUDE.md.bak' then remove Powerhouse sections."

      # Add deferral line if not present
      if ! grep -qF "powervetra" "$claude_md"; then
        # Insert after first heading
        sed -i "0,/^# /{/^# /a\\\\n$powervetra_line}" "$claude_md"
        ok "Added powervetra deferral line"
      else
        ok "Powervetra deferral already present"
      fi
    else
      # Scenario 3: Has CLAUDE.md but no Powerhouse content
      if ! grep -qF "powervetra" "$claude_md"; then
        sed -i "0,/^# /{/^# /a\\\\n$powervetra_line}" "$claude_md"
        ok "Added powervetra deferral line (Scenario 3)"
      else
        ok "Powervetra deferral already present"
      fi
    fi
  fi

  # 3. MCP config
  echo ""
  echo "3/6  MCP configuration..."

  local mcp_config="$repo_root/.claude/mcp.json"
  if [[ -f "$mcp_config" ]]; then
    ok "mcp.json already exists"
  else
    info "Reactor MCP connects Claude to the Powerhouse drive API (requires 'ph vetra' running on port 4001)"
    read -rp "  Set up Reactor MCP for this repo? [y/N] " use_reactor
    if [[ "$use_reactor" =~ ^[Yy]$ ]]; then
      cp "$SCRIPT_DIR/templates/mcp-template.json" "$mcp_config"
      ok "Created .claude/mcp.json with reactor-mcp"
    else
      info "Skipped — no MCP config needed"
    fi
  fi

  # 4. Project settings
  echo ""
  echo "4/6  Project settings..."

  local abs_path
  abs_path="$(cd "$repo_root" && pwd)"
  local slug
  slug="$(echo "$abs_path" | sed 's|/|-|g')"
  local project_dir="$HOME/.claude/projects/$slug"

  mkdir -p "$project_dir/memory"

  if [[ -f "$project_dir/settings.json" ]]; then
    ok "settings.json already exists"
  else
    # Copy template and fix the gitnexus hook path
    cp "$SCRIPT_DIR/templates/settings-template.json" "$project_dir/settings.json"
    ok "Created settings.json from template"
    info "Review and customize permissions in: $project_dir/settings.json"
  fi

  # 5. Bootstrap memory
  echo ""
  echo "5/6  Memory..."

  local memory_file="$project_dir/memory/MEMORY.md"
  if [[ -f "$memory_file" ]]; then
    ok "MEMORY.md already exists"
  else
    echo "# Project Memory" > "$memory_file"
    ok "Bootstrapped MEMORY.md"
  fi

  # 6. GitNexus indexing
  echo ""
  echo "6/6  GitNexus indexing..."

  if command -v npx &>/dev/null && [[ -f "$repo_root/package.json" ]]; then
    read -rp "  Run 'npx gitnexus analyze' to index this repo? [y/N] " run_gitnexus
    if [[ "$run_gitnexus" =~ ^[Yy]$ ]]; then
      (cd "$repo_root" && npx gitnexus analyze)
      ok "Indexed"
    else
      info "Skipped — run 'npx gitnexus analyze' later if needed"
    fi
  else
    info "Skipped — npx not found or no package.json"
  fi

  echo ""
  echo "═══ Repo setup complete ═══"
  echo ""
  echo "Next steps:"
  echo "  1. Review permissions in: $project_dir/settings.json"
  echo "  2. Open repo in Claude Code: cd $repo_root && claude"
  echo "  3. Test: /apeiron-business-analyst (should load without errors)"
}

# ── Main ─────────────────────────────────────────────────────────────

usage() {
  echo "Usage: $0 <--user-setup|--repo-setup>"
  echo ""
  echo "  --user-setup   One-time machine setup (skills, hooks, CLAUDE.md, vault)"
  echo "  --repo-setup   Per-repo setup (symlinks, CLAUDE.md, mcp, memory)"
  echo ""
  echo "Requires apeiron.config.yaml — copy from apeiron.config.example.yaml"
  exit 1
}

[[ $# -ge 1 ]] || usage

check_prerequisites
load_config

case "$1" in
  --user-setup) user_setup ;;
  --repo-setup) repo_setup ;;
  *)            usage ;;
esac
