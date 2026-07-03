---
name: jenkins-to-gh-actions
description: >-
  Convert the modular Jenkins pipeline to GitHub Actions workflows. Use when
  migrating off Jenkins, generating .github/workflows from pipeline/stages,
  or exporting CI to GitHub Actions.
---

# Jenkins → GitHub Actions (Cursor)

> **Extends**: [skills/universal/SKILL-jenkins-to-gh-actions.md](../universal/SKILL-jenkins-to-gh-actions.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Read Source Pipeline

Read in order:
1. `config/pipeline.config.yml` — filter `enabled: true` stages
2. `pipeline/Jenkinsfile` — stage order and environment
3. Each enabled `pipeline/stages/NN-*.groovy` — extract `sh` commands

### 2. AskQuestion

- Output workflow layout: single `ci.yml` vs split (`ci.yml` + `deploy.yml`)
- GitHub secrets to reference (map from `config/.env.example` keys)
- Branches/triggers (`push`, `pull_request`, `workflow_dispatch`)
- Whether disabled stages should appear as commented jobs or be omitted
- Target runner (`ubuntu-latest` default)

### 3. CreatePlan (required)

**CreatePlan** with:
- Enabled stage → GH Actions job mapping
- `needs:` dependency graph
- Secrets and env var table
- Output file paths under `.github/workflows/`

Wait for approval before writing workflow files.

### 4. Task Tool — One Subagent Per Stage

Spawn **Task** subagents (`subagent_type: generalPurpose`) — **one per enabled stage**.

**Subagent prompt template:**

```
Convert Jenkins stage pipeline/stages/<NN-name>.groovy to a GitHub Actions job.

Stage config key: <key>
Groovy source: <file contents summary>
Jenkinsfile env vars: <relevant env>

Output:
- jobs.<job-id> YAML block with steps translated from sh blocks
- Required secrets/env for this job
- Suggested needs: dependencies based on pipeline order

Use actions/checkout@v4 where checkout is needed.
Preserve commands verbatim where possible.
```

Run independent stage translations in parallel; assemble into workflow file(s) after all return.

### 5. Write and Document

1. Create `.github/workflows/*.yml` from merged subagent output.
2. Add required secrets list to workflow comments or project README.

No `pipeline.sh` command generates GH Actions output — validation is manual review plus optional:

```bash
# If actionlint is available
command -v actionlint && actionlint .github/workflows/*.yml
```

## Checklist

```
- [ ] Enabled stages identified from config
- [ ] AskQuestion: triggers and secrets confirmed
- [ ] CreatePlan: approved
- [ ] Task: one subagent per enabled stage
- [ ] .github/workflows/*.yml written
- [ ] Secrets documented
```
