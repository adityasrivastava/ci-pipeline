---
name: pipeline-clean-teardown
description: >-
  Clean and tear down local pipeline infrastructure to start from scratch.
  Use when resetting Jenkins, clearing Docker volumes, or recovering from a
  broken local dev environment.
---

# Clean and Teardown (Cursor)

> **Extends**: [skills/universal/SKILL-clean-teardown.md](../universal/SKILL-clean-teardown.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion (required before destructive actions)

| Question | Command |
|----------|---------|
| Teardown only or full reset with setup? | `clean` vs `reset` |
| Reset `config/.env` to defaults? | `--reset-env` |
| Shared/existing Jenkins? | abort `reset`; use `teardown apps` only |

Do not run `reset` or `--reset-env` without user confirmation.

### 2. Shell execution

Run from repo root with `required_permissions: ["all"]`:

```bash
./pipeline.sh clean
./pipeline.sh reset
./pipeline.sh reset --reset-env
./pipeline.sh validate
```

For streaming Jenkins logs after reset: `./pipeline.sh jenkins logs` with `block_until_ms: 0`.

### 3. Task Subagent Strategy (optional)

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Infra | `shell` | Run `clean` / `reset`, check container list |
| Verify | `shell` | `validate`, `pipeline dry-run`, curl Jenkins login |

Run **Infra** first; **Verify** only after reset succeeds.

### 4. Post-reset

- Report Jenkins URL: `http://localhost:${JENKINS_PORT:-8080}`
- If user had onboarded projects: offer `./pipeline.sh jenkins seed <name>`
- Point to [01-first-time-setup.md](../../playbooks/cursor/01-first-time-setup.md) for fresh clones

## Slash command

Users can invoke: `/clean-teardown` (see `.cursor/commands/clean-teardown.md`).
