---
name: pipeline-setup-questions
description: >-
  Collect project-specific answers and configure the enterprise Jenkins CI/CD
  pipeline (pipeline.config.yml, .env). Use when onboarding a new project,
  initial pipeline setup, or configuring stages and registry settings.
---

# Setup Questions (Cursor)

> **Extends**: [skills/universal/SKILL-setup-questions.md](../universal/SKILL-setup-questions.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion (before any file writes)

Use **AskQuestion** to collect answers. Batch related questions; do not guess defaults for required fields.

**Required questions:**
- Project name (`project.name`)
- Language stack (`project.language`: python | node | polyglot | other)
- Container registry (`DOCKER_REGISTRY`)
- Services to build (list for `stages.build.services`)
- Target environments (dev / staging / prod)
- Stages to disable (e.g. `dast`, `deploy_prod`)

**Optional questions:**
- SonarQube enabled?
- Security scan fail severity (`HIGH` | `CRITICAL` | `MEDIUM`)?
- E2E browser (`chromium` | `firefox` | `webkit`)?
- Prod deploy requires manual approval?
- Notification channels on failure?

If AskQuestion is unavailable, ask the same questions conversationally and wait for answers.

### 2. CreatePlan (required)

Before editing `config/pipeline.config.yml` or `config/.env`, call **CreatePlan** with:
- Summary of collected answers
- Files to create/modify
- Stage enable/disable matrix
- Any secrets to document in `.env.example` (never commit real secrets)

Proceed to file writes only after the user approves the plan (or for trivial single-field changes).

### 3. Apply Configuration

1. Create or verify `projects/<name>/` (from `projects/_template/` or user code).
2. Update `config/pipeline.config.yml`: `project.name`, `project.root: projects/<name>`, stage toggles.
3. Copy `config/.env.example` → `config/.env` if missing; set `PROJECT_NAME` and `PROJECT_ROOT=projects/<name>`.
4. Or run `./pipeline.sh onboard <name>` after the project folder exists.
5. Adjust `pipeline/Jenkinsfile` only if stage keys change.

For the full workflow, prefer [SKILL-onboard-project.md](../universal/SKILL-onboard-project.md).

### 4. Validate via Shell

```bash
./pipeline.sh onboard <name>     # wire projects/<name>/ + validate
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Run both via the **Shell** tool. Fix errors before reporting completion.

## Checklist

```
- [ ] AskQuestion: all required answers collected
- [ ] CreatePlan: approved
- [ ] config/pipeline.config.yml updated
- [ ] config/.env configured
- [ ] ./pipeline.sh validate passed
- [ ] ./pipeline.sh pipeline dry-run passed
```
