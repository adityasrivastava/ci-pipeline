---
name: pipeline-start
description: >-
  Start local pipeline infrastructure (Jenkins, apps, seeded jobs). Use after
  a fresh clone, after clean-teardown, or when bringing the local dev
  environment back online.
---

# Start Pipeline (Cursor)

> **Extends**: [skills/universal/SKILL-start-pipeline.md](../universal/SKILL-start-pipeline.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion

| Question | Command |
|----------|---------|
| First-time or restart? | `setup` vs `start` |
| Jenkins, apps, sample, or all? | see command table in universal skill |
| Seed/build active project? | `jenkins seed` / `jenkins build` |
| Existing Jenkins instance? | `jenkins existing` |

Skip questions when user already specified scope (e.g. `/start-pipeline jenkins only`).

Read `config/pipeline.config.yml` → `project.name` for seed/build targets.

### 2. Shell execution

Run from repo root with `required_permissions: ["all"]`:

```bash
./pipeline.sh setup
./pipeline.sh start
./pipeline.sh start apps
./pipeline.sh start sample
./pipeline.sh jenkins seed <name>
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Jenkins logs if hung: `./pipeline.sh jenkins logs` with `block_until_ms: 0`.

### 3. Task Subagent Strategy (optional)

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Infra | `shell` | `setup` / `start`, port checks |
| Config | `explore` | `config/.env`, `pipeline.config.yml` |
| Verify | `shell` | `validate`, curl Jenkins login |

Run **Infra** first; **Verify** after start succeeds.

### 4. Post-start

- Report Jenkins: `http://localhost:${JENKINS_PORT:-8080}`
- Report job URL: `http://localhost:8080/job/<name>/`
- Suggest `./pipeline.sh jenkins build` or `./pipeline.sh demo`

## Slash commands

- `/start-pipeline` — full workflow (`.cursor/commands/start-pipeline.md`)
- `/start` — shortcut alias (`.cursor/commands/start.md`)

Pair with `/clean-teardown` or `/reset` for tear-down + bring-up cycles.
