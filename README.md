# Apeiron Skills

Shared Claude Code skills, hooks, and templates for Powerhouse document model development.

This is the Powerhouse-specific version of a business analysis pipeline: the stages follow Powerhouse's patterns, document model conventions and delivery lifecycle, from requirements to reducers, editors and subgraphs.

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

1. **Claude Code** CLI installed and authenticated:
   ```bash
   npm install -g @anthropic-ai/claude-code
   claude auth login
   ```
2. **Obsidian** installed — [obsidian.md](https://obsidian.md/)
3. **bun** installed — `curl -fsSL https://bun.sh/install | bash`
4. **Node.js 18+** (for GitNexus)

## Setup

### 1. Clone this repo

```bash
git clone https://github.com/apeiron-M/apeiron-skills.git ~/apeiron-skills
cd ~/apeiron-skills
```

### 2. Create your config

```bash
cp apeiron.config.example.yaml apeiron.config.yaml
```

Edit `apeiron.config.yaml`:

```yaml
vault_path: ~/knowledge          # where the shared vault will be cloned
username: your-name              # for commit attribution
vault_remote: "https://github.com/apeiron-M/powerhouse-knowledge.git"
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
- Clone the shared vault from `vault_remote` to `vault_path`

### 4. Open the vault in Obsidian

Since the shared vault was cloned with all content (97 domain notes, templates, etc.), just open it:

1. Open Obsidian → "Open folder as vault" → select your `vault_path` (e.g. `~/knowledge`)
2. That's it — the vault is already scaffolded. **Do NOT run `/setup`** — that would overwrite existing content.
3. Verify in Claude Code: `claude` then `/health`

> **Note:** `/setup` is only for creating a vault from scratch. Since we're using a shared canonical vault, skip it.

### 5. Install marketplace skills

The Apeiron skills delegate to marketplace skills. Install them in Claude Code:

```bash
claude plugin install requirements-clarity
claude plugin install faion-business-analyst
claude plugin install pricing-strategy
claude plugin install agile-product-owner
claude plugin install frontend-to-backend-requirements
claude plugin install simplify
claude plugin install react-best-practices
claude plugin install frontend-design
claude plugin install ui-ux-pro-max
claude plugin install web-design-guidelines
claude plugin install webapp-testing
claude plugin install visual-explainer
```

See [Which skill uses what](#which-skill-uses-what) for details on each.

### 6. Set up a Powerhouse repo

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

### 7. Verify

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

The Apeiron skills delegate to marketplace skills that are **not included** in this repo. Install them after user setup using `claude plugin install <name>`.

### Which skill uses what

| Marketplace Skill | Used By |
|-------------------|---------|
| `requirements-clarity` | BA (100-point scoring loop for vague requirements) |
| `faion-business-analyst` | BA, Architect (BABOK structured methodology) |
| `pricing-strategy` | BA (pricing/billing/monetization analysis) |
| `agile-product-owner` | BA, Coordinator (user stories, sprint planning) |
| `frontend-to-backend-requirements` | BA, Reviewer (frontend data needs docs) |
| `simplify` | Developer, Reviewer (post-implementation quality check) |
| `react-best-practices` | Developer (React/Next.js performance patterns) |
| `frontend-design` | Developer (distinctive UI components) |
| `ui-ux-pro-max` | Developer (design systems, palettes, fonts) |
| `web-design-guidelines` | Developer (accessibility compliance) |
| `webapp-testing` | Developer, Reviewer (Playwright UI testing) |
| `visual-explainer` | Architect, Reviewer (HTML diagrams and audit reports) |

**Without these, Apeiron will still work** — but Claude will use general knowledge instead of the specialized prompt for that task.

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

## Related Repos

| Repo | Purpose |
|------|---------|
| [powerhouse-knowledge](https://github.com/apeiron-M/powerhouse-knowledge) | Shared canonical Obsidian vault (97 domain notes, templates, team goals) |
| [arscontexta](https://github.com/agenticnotetaking/arscontexta) | Ars Contexta plugin (vault management, note extraction, health checks) |

## Evals

`evals/apeiron/` is an autoresearch-style lab for these skills: fixed Powerhouse scenarios (the real `subscription-instance` schema with an invented feature), rubrics from the powervetra conventions, and a bench that runs each stage with and without the skill and scores both with a three-vote judge. Results, kept and rejected experiments, and open items are in `evals/apeiron/README.md`; every run is in `evals/apeiron/results.tsv`.

```
cd evals/apeiron && python3 bench.py --stages architect --variants skill --tag my-change --desc "what changed"
```

## Related

[agency-ba-skills](https://github.com/apeiron-M/agency-ba-skills) is the stack-agnostic version of this pipeline, for agency and consulting work on any company's stack.
