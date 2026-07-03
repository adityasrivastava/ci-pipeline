---
name: pipeline-add-stage
description: >-
  Add a new stage to the modular Jenkins pipeline (pipeline/stages/*.groovy,
  Jenkinsfile, pipeline.config.yml). Use when adding a new CI/CD stage, job,
  or pipeline step to the enterprise framework.
---

# Add Pipeline Stage (Cursor)

> **Extends**: [skills/universal/SKILL-add-stage.md](../universal/SKILL-add-stage.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion

Before generating any files:
- Stage display name and config key (`snake_case`)
- Position in pipeline (after which existing stage?)
- What commands/tools does the stage run?
- Dependencies (built images, deployed env, artifacts)?
- Default `enabled: true` or `false`?
- Config options beyond `description` (tools, thresholds, services)?

Determine the next `NN-` prefix by listing `pipeline/stages/`:

```bash
ls -1 pipeline/stages/*.groovy | sort
```

### 2. CreatePlan (required)

**CreatePlan** listing:
- New filename: `pipeline/stages/NN-<kebab-name>.groovy`
- Jenkinsfile `stage()` block insertion point
- `pipeline.config.yml` entry
- Whether `scripts/validate-config.sh` stage count must increment
- Dependency on other stages

Approve before writing.

### 3. Task Tool — Spawn Subagent Per Stage File

When adding **one** stage, spawn a single focused **Task** subagent.

When adding **multiple** stages, spawn **one subagent per stage file** (parallel).

**Subagent prompt template:**

```
Create Jenkins pipeline stage file pipeline/stages/<NN-name>.groovy for the enterprise CI/CD framework.

Stage: <display name>
Config key: <snake_case_key>
Commands: <user requirements>
Project root: <path relative to WORKSPACE>
Insert after: <prior stage>

Requirements:
- return { ... } closure pattern
- echo '=== Stage: <Name> ==='
- Use dir(projectDir) and sh blocks
- Also output the Jenkinsfile stage() block and config YAML block

Reference existing stage: pipeline/stages/01-build.groovy for style.
```

The parent agent merges subagent output into the three framework files.

### 4. Validate via Shell

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

If validation fails on stage count, update `scripts/validate-config.sh` expected count.

## Checklist

```
- [ ] AskQuestion: stage requirements collected
- [ ] CreatePlan: approved
- [ ] Task: subagent per new stage file
- [ ] pipeline/stages/NN-*.groovy created
- [ ] Jenkinsfile updated
- [ ] pipeline.config.yml updated
- [ ] ./pipeline.sh validate && pipeline dry-run passed
```
