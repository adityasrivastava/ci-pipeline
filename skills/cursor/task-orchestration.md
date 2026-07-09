# Task Orchestration (Cursor)

> **Canonical reference:** [docs/SUBAGENT-GUIDE.md](../../docs/SUBAGENT-GUIDE.md)

## Onboarding subagents

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Repo scout | `explore` | Scan `projects/<name>/` for Dockerfiles, tests, CI files |
| Config author | `generalPurpose` | Edit `pipeline.config.yml` and `.env` |
| Validator | `shell` | `./pipeline.sh validate`, `pipeline dry-run`, `onboard` |

Spawn **Repo scout** first; then **Config author** and **Validator** in parallel.

## General pattern

- Parent agent reads config and orchestrates
- One subagent per focused task (stage, workflow file, failed stage)
- Always end with `./pipeline.sh validate` and `./pipeline.sh pipeline dry-run`
