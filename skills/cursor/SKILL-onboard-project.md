---
name: pipeline-onboard-project
description: >-
  Onboard an existing application into the enterprise Jenkins CI/CD pipeline
  under projects/<name>/. Use when adding a new project folder, wiring
  pipeline.config.yml, seeding Jenkins jobs, or automating repeat onboarding.
---

# Onboard Project (Cursor)

> **Extends**: [skills/universal/SKILL-onboard-project.md](../universal/SKILL-onboard-project.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion (before any file writes)

Batch related questions via **AskQuestion**. Do not guess required fields.

| Question | Config target |
|----------|---------------|
| Project name | `project.name`, `PROJECT_NAME` |
| Copy from `_template` or existing path? | `projects/<name>/` |
| Language stack | `project.language` |
| Services to build | `stages.build.services` |
| Registry | `DOCKER_REGISTRY` |
| Day-one stages | `stages.*.enabled` flags |
| Seed Jenkins job now? | `./pipeline.sh jenkins seed` |

Also read [SKILL-setup-questions.md](../universal/SKILL-setup-questions.md) for the full questionnaire.

If AskQuestion is unavailable, ask conversationally and wait for answers.

### 2. CreatePlan (required)

Before editing `config/pipeline.config.yml`, `config/.env`, or creating `projects/<name>/`, call **CreatePlan** with:

- Project path: `projects/<name>/`
- Stage enable/disable matrix
- Files to create or modify
- Validation commands to run after

Proceed only after user approval (except trivial single-field fixes).

### 3. Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Repo scout | `explore` | Scan `projects/<name>/` for Dockerfiles, tests, existing CI |
| Config author | `generalPurpose` | Edit `pipeline.config.yml` and `.env` |
| Validator | `shell` | Run `validate`, `pipeline dry-run`, optional `onboard` |

Spawn **Repo scout** first. Then **Config author** and **Validator** in parallel.

### 4. Apply Changes

1. Create or verify `projects/<name>/` (from `_template` or user code).
2. Create `projects/<name>/pipeline.config.yml` (from `_template` if missing).
3. Set `PROJECT_ROOT=projects/<name>` in `config/.env` for local CLI.
4. Never commit real secrets to `.env`.

### 5. Validate via Shell

```bash
./pipeline.sh onboard <name>           # wire config + validate
./pipeline.sh onboard <name> --seed    # + Jenkins job
./pipeline.sh onboard <name> --build   # + trigger build
```

Or step by step:

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

### 6. Document

Add or update `projects/<name>/README.md` with Jenkins job URL and enabled stages.

## Checklist

```
- [ ] AskQuestion: required answers collected
- [ ] CreatePlan: approved
- [ ] projects/<name>/ exists with Dockerfiles + tests
- [ ] projects/<name>/pipeline.config.yml exists with stage toggles
- [ ] config/.env: PROJECT_ROOT = projects/<name>
- [ ] ./pipeline.sh validate passed
- [ ] ./pipeline.sh pipeline dry-run passed
- [ ] Jenkins job seeded (if requested)
```

## Cursor Automation

For repeat hands-off runs, see [docs/CURSOR-AUTOMATION-ONBOARD.md](../../docs/CURSOR-AUTOMATION-ONBOARD.md).

## Key Files

- `projects/<name>/` — application code
- `projects/_template/` — scaffold to copy
- `projects/<name>/pipeline.config.yml` — per-project stage toggles
- `config/pipeline.config.yml` — global fallback for repo-root demos
- `config/.env` — `PROJECT_NAME`, `PROJECT_ROOT`, registry
- `pipeline/Jenkinsfile.local` — local Jenkins (no Git)
