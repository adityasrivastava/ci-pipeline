---
name: pipeline-remove-stage
description: >-
  Remove or disable a Jenkins pipeline stage (pipeline/stages/*.groovy,
  Jenkinsfile, pipeline.config.yml). Use when deleting a CI/CD stage, dropping
  an optional step, or simplifying the enterprise pipeline framework.
---

# Remove Pipeline Stage (Cursor)

> **Extends**: [skills/universal/SKILL-remove-stage.md](../universal/SKILL-remove-stage.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Identify Target

```bash
ls -1 pipeline/stages/*.groovy | sort
grep -n "isStageEnabled\|loadStage" pipeline/Jenkinsfile
```

Map user request → config key (`snake_case`) → `pipeline/stages/NN-name.groovy` → Jenkinsfile block.

### 2. AskQuestion

- Which stage to remove (display name or config key)?
- **Soft remove** (`enabled: false`) or **hard remove** (delete files)?
- Is this a built-in stage (00–13) or custom (14+)?
- Should dependent stages also be disabled (e.g. remove `deploy_staging` → disable `e2e_tests`)?

Default to soft remove for built-in stages unless the user explicitly wants permanent deletion.

### 3. CreatePlan (required for hard remove)

**CreatePlan** listing:

- Removal type: soft vs hard
- Files to delete or edit (`.groovy`, `Jenkinsfile`, `pipeline.config.yml`, `.env.example`)
- Whether `NN-` renumbering is required
- `scripts/validate-config.sh` expected count change
- Dependent stages to disable
- Rollback: `git checkout` paths

Trivial soft remove (single `enabled: false` flip) may skip CreatePlan.

### 4. Task Tool — Focused Subagent (hard remove)

Spawn one **Task** subagent (`subagent_type: generalPurpose`) scoped to the removal:

**Subagent prompt template:**

```
Remove Jenkins pipeline stage from the enterprise CI/CD framework.

Stage: <display name>
Config key: <snake_case_key>
File: pipeline/stages/<NN-name>.groovy
Removal type: hard | soft

Tasks:
- List Jenkinsfile block to delete (or post-notify section)
- List config YAML block to remove or disable
- List .env.example vars to remove
- Whether stages NN+ must be renumbered
- New validate-config.sh stage count

Rules:
- Do not remove checkout/build without explicit user confirmation
- Preserve return { } pattern in any remaining stages
- Output exact diffs for Jenkinsfile and config

Reference: skills/universal/SKILL-remove-stage.md
```

Parent agent applies subagent output across all affected files.

### 5. Validate via Shell

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

If validation fails on stage count, update `scripts/validate-config.sh` expected count.

## Checklist

```
- [ ] AskQuestion: soft vs hard remove confirmed
- [ ] Target stage and dependencies identified
- [ ] CreatePlan: approved (hard remove)
- [ ] Task: subagent for hard remove (if applicable)
- [ ] pipeline.config.yml updated
- [ ] Groovy file deleted (hard remove)
- [ ] Jenkinsfile block removed (hard remove)
- [ ] .env.example / pipeline.sh cleaned up
- [ ] validate-config.sh count updated (hard remove)
- [ ] ./pipeline.sh validate && pipeline dry-run passed
```
