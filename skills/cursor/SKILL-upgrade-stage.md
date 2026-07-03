---
name: pipeline-upgrade-stage
description: >-
  Upgrade or modify an existing Jenkins pipeline stage (pipeline/stages/*.groovy,
  config). Use when changing stage logic, swapping tools, tightening gates, or
  updating deploy/test commands in the enterprise pipeline framework.
---

# Upgrade Pipeline Stage (Cursor)

> **Extends**: [skills/universal/SKILL-upgrade-stage.md](../universal/SKILL-upgrade-stage.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Identify Target

Read the existing stage:

```bash
ls pipeline/stages/*<keyword>*.groovy
```

Map config key via `pipeline/Jenkinsfile` `isStageEnabled()` call and `config/pipeline.config.yml`.

### 2. AskQuestion

- Which stage to upgrade (name or file)?
- What changes are required (tools, commands, gates, env vars)?
- Should config schema change (`pipeline.config.yml`)?
- Breaking change or backward-compatible?
- Local test command available (`./pipeline.sh test <type>`)?

### 3. CreatePlan (required for non-trivial changes)

Use **CreatePlan** when changes touch more than one file or alter stage behavior significantly.

Plan must list:
- Files to modify (`.groovy`, config, `.env.example`, Jenkinsfile `when` block)
- Before/after behavior summary
- Rollback approach (single-file revert)

Trivial one-line fixes inside a stage file may skip CreatePlan.

### 4. Task Tool — Focused Subagent

Spawn one **Task** subagent (`subagent_type: generalPurpose`) scoped to the single stage:

**Subagent prompt template:**

```
Upgrade Jenkins stage pipeline/stages/<NN-name>.groovy.

Current file: <read and include>
Requested changes: <user requirements>
Config section: config/pipeline.config.yml → stages.<key>

Rules:
- Preserve return { } closure pattern
- Keep ${WORKSPACE} paths
- Match style of sibling stages
- List any config/.env.example changes needed

Output the complete updated .groovy file and config diff.
```

Parent agent applies changes and updates related files from subagent output.

### 5. Validate via Shell

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Run stage-appropriate local tests when applicable:

| Stage key | Command |
|-----------|---------|
| `unit_tests` | `./pipeline.sh test unit` |
| `integration` | `./pipeline.sh test integration` |
| `e2e_tests` | `./pipeline.sh test e2e` |
| `build` / deploy | `./pipeline.sh sample run` |

## Checklist

```
- [ ] Target stage identified
- [ ] AskQuestion: change scope confirmed
- [ ] CreatePlan: approved (if non-trivial)
- [ ] Task: focused subagent for stage file
- [ ] Config/env updated if needed
- [ ] ./pipeline.sh validate && pipeline dry-run passed
- [ ] Stage-specific local test passed (if applicable)
```
