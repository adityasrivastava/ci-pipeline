---
name: gh-actions-to-jenkins
description: >-
  Migrate GitHub Actions workflows to the modular Jenkins pipeline framework
  (pipeline/stages/*.groovy, Jenkinsfile, pipeline.config.yml). Use when
  converting .github/workflows to Jenkins or porting CI from GitHub Actions.
---

# GitHub Actions → Jenkins (Cursor)

> **Extends**: [skills/universal/SKILL-gh-actions-to-jenkins.md](../universal/SKILL-gh-actions-to-jenkins.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Discover Workflows

Use **Shell** to list workflow files:

```bash
find . -path '*/.github/workflows/*.yml' -o -path '*/.github/workflows/*.yaml' 2>/dev/null
```

Read each workflow. Build a job → stage mapping table before generating code.

### 2. AskQuestion

Collect migration context:
- Source workflow file(s) to migrate (if multiple, priority order)
- Target project root within workspace
- Jenkins trigger model (multibranch / manual / webhook — informational)
- Secrets mapping: which `secrets.*` → Jenkins credential IDs or `config/.env` keys
- Stages to skip or leave disabled in `pipeline.config.yml`
- Whether to preserve GH Actions matrix as Groovy `parallel`

### 3. CreatePlan (required)

**CreatePlan** must include:
- Job-to-stage mapping table (GH job name → config key → `NN-name.groovy`)
- New vs reuse stage files
- Env var and secrets migration list
- Jenkinsfile insertion points
- Estimated file change list

Do not write stage files until the plan is approved.

### 4. Task Tool — One Subagent Per Stage

Spawn focused subagents via **Task** (`subagent_type: generalPurpose`) — **one subagent per stage file** being generated or updated.

**Subagent prompt template:**

```
Migrate GitHub Actions job "<JOB_NAME>" to Jenkins stage file pipeline/stages/<NN-name>.groovy.

Source workflow: <path>
Job YAML excerpt: <relevant steps>

Follow framework pattern:
- return { ... } closure
- echo '=== Stage: <Name> ==='
- Use ${WORKSPACE}/<project-root> for paths
- Translate uses: actions to sh blocks

Also provide the Jenkinsfile stage() block and pipeline.config.yml entry.
Do not modify unrelated stage files.
```

Launch subagents **in parallel** when stages are independent. Merge results sequentially into repo files.

### 5. Integrate and Validate

After all subagents complete:
1. Update `pipeline/Jenkinsfile` with new/updated `stage()` blocks in dependency order.
2. Update `config/pipeline.config.yml`.
3. Update `config/.env.example` with new env vars.

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

## Checklist

```
- [ ] Workflows discovered and mapped
- [ ] AskQuestion: secrets and scope confirmed
- [ ] CreatePlan: approved
- [ ] Task: one subagent per stage (parallel where safe)
- [ ] Jenkinsfile + config integrated
- [ ] ./pipeline.sh validate && pipeline dry-run passed
```
