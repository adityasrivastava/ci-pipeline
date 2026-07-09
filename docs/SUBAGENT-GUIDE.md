# Subagent Guide (Cursor)

How to use focused subagents to generate and extend pipeline stages without consuming large context windows.

## Why subagents?

Each pipeline stage is an independent Groovy module. Generating all 14 stages in one agent session uses excessive context. Instead:

- **Parent agent** reads `pipeline.config.yml` and orchestrates
- **Subagent per stage** reads one skill file and writes one stage file
- Context stays small and focused

```mermaid
flowchart LR
  Parent[Parent Agent] -->|reads config| Config[pipeline.config.yml]
  Parent -->|spawns| SA1[Subagent: build]
  Parent -->|spawns| SA2[Subagent: security]
  Parent -->|spawns| SA3[Subagent: e2e]
  SA1 --> F1[01-build.groovy]
  SA2 --> F2[04-security-scan.groovy]
  SA3 --> F3[09-e2e-tests.groovy]
```

## When to spawn subagents

| Task | Subagent strategy |
|------|-------------------|
| Add one stage | 1 subagent for the new stage file + 1 for Jenkinsfile/config updates |
| Migrate GH Actions | 1 subagent per workflow file |
| Upgrade a stage | 1 subagent scoped to that stage only |
| Full project onboarding | 1 config subagent + 1 subagent per enabled stage |
| Troubleshoot | 1 subagent per failed stage |

## Cursor workflow

### 1. Ask questions first

Use `AskQuestion` (via `skills/cursor/SKILL-onboard-project.md` or `SKILL-setup-questions.md`) to collect:
- Project language and services
- Jenkins mode (Docker vs existing)
- Which stages to enable
- Registry and credentials

### 2. Create a plan

For multi-file changes, use `CreatePlan` before writing:
- Which stages to generate
- File paths to create/modify
- Validation commands to run after

### 3. Spawn focused subagents

Example prompt for parent agent:

```
Read skills/cursor/SKILL-add-stage.md
Read config/pipeline.config.yml
For each new stage, spawn a Task subagent with:
  - The stage skill content
  - The stage name and config
  - Instruction to write ONLY pipeline/stages/NN-name.groovy
After all subagents complete, update Jenkinsfile and run ./pipeline.sh pipeline dry-run
```

### 4. Validate

Always end with:

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

## Subagent prompt template

```markdown
You are a focused pipeline stage generator.

Read: skills/universal/SKILL-add-stage.md
Stage: {stage_name}
Config: {relevant pipeline.config.yml section}

Write ONLY: pipeline/stages/{NN}-{stage_name}.groovy

Requirements:
- Return a Groovy closure: return { ... }
- Use env vars from config/.env
- Match patterns in existing stage files
- Do not modify other files
```

## Skills and playbooks for subagents

| Action | Cursor skill | Cursor playbook |
|--------|-------------|-----------------|
| Onboarding | `skills/cursor/SKILL-onboard-project.md` | `playbooks/cursor/02-onboard-new-project.md` |
| Add stage | `skills/cursor/SKILL-add-stage.md` | `playbooks/cursor/03-add-pipeline-stage.md` |
| GH Actions migration | `skills/cursor/SKILL-gh-actions-to-jenkins.md` | `playbooks/cursor/04-migrate-gh-actions-to-jenkins.md` |
| Upgrade stage | `skills/cursor/SKILL-upgrade-stage.md` | — |
| E2E setup | `skills/cursor/SKILL-e2e-playwright.md` | `playbooks/cursor/06-run-sample-e2e.md` |

## Project skill stubs

`.cursor/skills/` contains stubs that point to `skills/cursor/` for automatic discovery in Cursor Agent mode.

## Non-Cursor users

Use `skills/universal/` and `playbooks/universal/` — paste into any AI chat. The subagent pattern maps to:
- **Copilot**: new chat session per stage
- **Claude Code**: separate `claude` invocation per stage
- **Manual**: follow playbook steps yourself
