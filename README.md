# Apeiron Skills

Shared Claude Code skills, hooks, and templates for Powerhouse document model development.

## What's Included

| Directory | Contents |
|-----------|----------|
| `skills/` | 5 Apeiron workflow skills + PowerVetra domain skill |
| `hooks/` | GitNexus pre/post tool-use hooks for code intelligence |
| `templates/` | CLAUDE.md templates, settings, MCP config |

### Skills

| Skill | Stage | Purpose |
|-------|-------|---------|
| `apeiron-business-analyst` | 1: Analyst | Requirements gathering and structuring |
| `apeiron-architect` | 2: Architect | Schema design, module/operation planning |
| `apeiron-developer` | 3: Developer | Implementation (reducers, editors, subgraphs) |
| `apeiron-reviewer` | 4: Reviewer | Schema audit, delivery checklist, query verification |
| `apeiron-coordinator` | Cross-cutting | Dependency tracking, deadlines, escalation |
| `powervetra` | Domain | Powerhouse/Vetra ecosystem conventions and tools |

## Prerequisites

- [Claude Code](https://claude.ai/claude-code) CLI installed and authenticated
- [Obsidian](https://obsidian.md/) installed
- `bun` installed (`curl -fsSL https://bun.sh/install | bash`)
- Node.js 18+ (for GitNexus)

## Setup

### 1. Clone this repo

```bash
git clone <this-repo-url> ~/apeiron-skills
cd ~/apeiron-skills
```

### 2. Create your config

```bash
cp apeiron.config.example.yaml apeiron.config.yaml
```

Edit `apeiron.config.yaml`:

```yaml
vault_path: ~/knowledge          # where your Obsidian vault will live
username: your-name              # for commit attribution
vault_remote: ""                 # optional: git remote for shared vault
```

### 3. Run user setup (once per machine)

```bash
./install.sh --user-setup
```

This will:
- Symlink all skills to `~/.claude/skills/`
- Copy GitNexus hooks to `~/.claude/hooks/`
- Generate `~/.claude/CLAUDE.md` with your vault path
- Install the Ars Contexta plugin (if not already installed)
- Optionally clone a shared vault

### 4. Create your Obsidian vault

1. Open Obsidian → "Create new vault" → use the path from your config
2. Open Claude Code anywhere: `claude`
3. Run `/setup` to scaffold the vault structure (folders, templates, MOCs)
4. Run `/health` to verify everything is wired

### 5. Set up a Powerhouse repo

```bash
cd ~/path/to/your-repo
~/apeiron-skills/install.sh --repo-setup
```

This will:
- Symlink skills into `.claude/skills/`
- Handle CLAUDE.md (creates or updates, depending on existing content)
- Optionally create `.claude/mcp.json` for reactor-mcp
- Bootstrap project settings and memory
- Optionally run GitNexus indexing

### 6. Verify

```bash
cd ~/path/to/your-repo
claude
```

Then test:
- `/health` — vault diagnostics should pass
- `/apeiron-business-analyst` — should load and read `self/goals.md`

## Repo Structure

```
apeiron-skills/
├── skills/
│   ├── apeiron-business-analyst/   # Stage 1: requirements
│   │   ├── SKILL.md
│   │   └── references/skill-map.md
│   ├── apeiron-architect/          # Stage 2: schema design
│   │   ├── SKILL.md
│   │   └── references/skill-map.md
│   ├── apeiron-developer/          # Stage 3: implementation
│   │   ├── SKILL.md
│   │   └── references/skill-map.md
│   ├── apeiron-reviewer/           # Stage 4: audit & approval
│   │   ├── SKILL.md
│   │   └── references/             # 5 reference files
│   ├── apeiron-coordinator/        # Cross-cutting: dependencies
│   │   ├── SKILL.md
│   │   └── references/             # 2 reference files
│   └── powervetra/                 # Domain skill (10 references)
│       ├── SKILL.md
│       └── references/
├── hooks/
│   └── gitnexus/
│       └── gitnexus-hook.cjs       # Pre/PostToolUse code intelligence
├── templates/
│   ├── global-claude-md.md         # ~/.claude/CLAUDE.md template
│   ├── claude-md-template.md       # Per-repo CLAUDE.md template
│   ├── settings-template.json      # Project settings with hooks
│   └── mcp-template.json           # Reactor MCP config
├── apeiron.config.example.yaml     # User config template
├── install.sh                      # Setup script
└── README.md
```

## Workflow

```
[Human: BA + SME]
        │
        ▼
┌───────────────────────┐
│  /apeiron-business-   │  → docs/prds/{name}-requirements.md
│   analyst             │
└───────────┬───────────┘
            ▼
┌───────────────────────┐
│  /apeiron-architect   │  → docs/prds/{name}-specs.md
└───────────┬───────────┘
            ▼
┌───────────────────────┐
│  /apeiron-developer   │  → reducers, editors, subgraphs
└───────────┬───────────┘
            ▼
┌───────────────────────┐
│  /apeiron-reviewer    │  → audit report, approval
└───────────────────────┘

/apeiron-coordinator ← invokable at any stage for dependency tracking
```

## Required Marketplace Skills

The Apeiron skills delegate to marketplace skills that are **not included** in this repo. Install them after user setup.

### Critical (Apeiron skills will reference these directly)

```bash
# In Claude Code, run /find-skills or install manually:
claude /install-skill requirements-clarity        # BA: 100-point scoring loop for vague requirements
claude /install-skill faion-business-analyst       # BA + Architect: BABOK methodology
claude /install-skill pricing-strategy             # BA: pricing/billing/monetization analysis
claude /install-skill agile-product-owner          # BA + Coordinator: user stories, sprint planning
claude /install-skill frontend-to-backend-requirements  # BA + Reviewer: frontend data needs docs
claude /install-skill simplify                     # Developer + Reviewer: post-implementation quality check
claude /install-skill react-best-practices         # Developer: React/Next.js performance patterns
claude /install-skill frontend-design              # Developer: distinctive UI components
claude /install-skill ui-ux-pro-max                # Developer: design systems, palettes, fonts
claude /install-skill web-design-guidelines        # Developer: accessibility compliance
claude /install-skill webapp-testing               # Developer + Reviewer: Playwright UI testing
claude /install-skill visual-explainer             # Architect + Reviewer: HTML diagrams and audit reports
```

### Which skill uses what

| Marketplace Skill | Used By |
|-------------------|---------|
| `requirements-clarity` | BA (vague requirements) |
| `faion-business-analyst` | BA, Architect (structured BA methodology) |
| `pricing-strategy` | BA (pricing/billing involved) |
| `agile-product-owner` | BA, Coordinator (user stories, sprint planning) |
| `frontend-to-backend-requirements` | BA, Reviewer (UI data needs → backend docs) |
| `simplify` | Developer, Reviewer (code quality check) |
| `react-best-practices` | Developer (editor performance) |
| `frontend-design` | Developer (distinctive UI) |
| `ui-ux-pro-max` | Developer (design systems) |
| `web-design-guidelines` | Developer (accessibility) |
| `webapp-testing` | Developer, Reviewer (Playwright testing) |
| `visual-explainer` | Architect, Reviewer (diagrams, audit reports) |

**Without these, Apeiron will still work** — but Claude will skip the delegated skill and handle the task with its general knowledge instead of the specialized prompt.

## Reviewer Reference Files

The `apeiron-reviewer` skill ships with reference files that are **repo-specific**:

| File | Purpose | Customize? |
|------|---------|------------|
| `applicable-models.md` | Registry of all document models | Yes — update for your repo's models |
| `cleanup-history.md` | What was removed and why | Yes — tracks your repo's cleanup |
| `query-field-mapping.md` | Verified subgraph queries | Yes — your repo's queries |
| `schema-audit-checklist.md` | Audit procedure | No — generic |
| `skill-map.md` | Skill delegation reference | No — generic |

After repo setup, update the repo-specific files with your project's models and queries.

## Updating Skills

Pull the latest from this repo and re-run user setup:

```bash
cd ~/apeiron-skills
git pull
./install.sh --user-setup
```

Skills are symlinked, so updates propagate to all repos immediately.
