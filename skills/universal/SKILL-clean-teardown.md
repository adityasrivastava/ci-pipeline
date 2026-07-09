## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Clean and Teardown (Start From Scratch)

Use this skill when the local pipeline environment is broken, stale, or needs a full reset. Stops all Docker/Podman stacks, removes volumes (including Jenkins data), clears `reports/`, and optionally re-runs setup.

**Related:** [pipeline-cli.md](pipeline-cli.md), [jenkins-docker.md](jenkins-docker.md), [playbooks/universal/07-troubleshoot-pipeline.md](../../playbooks/universal/07-troubleshoot-pipeline.md).

## When to Use

- Jenkins won't start or jobs are corrupted
- Port conflicts from orphaned compose stacks
- "Start over" after experimenting with demo/sample/onboarded apps
- Jenkins agent or Docker socket issues that `jenkins down` + `up` didn't fix

## Commands

| Goal | Command |
|------|---------|
| Stop everything, wipe volumes, clear reports | `./pipeline.sh clean` |
| Clean + fresh Jenkins + seeded demo job | `./pipeline.sh reset` |
| Reset + restore default `.env` | `./pipeline.sh reset --reset-env` |
| Stop apps only (keep Jenkins data) | `./pipeline.sh teardown apps` |
| Stop Jenkins, keep volumes | `./pipeline.sh teardown jenkins` |
| Jenkins full wipe only | `./pipeline.sh jenkins clean` |

## What Gets Removed

| Resource | `clean` / `reset` | `teardown apps` |
|----------|-------------------|-----------------|
| Demo + sample containers | yes | yes |
| Pipeline deploy stacks (`*-dev`, `*-staging`, `*-prod`) | yes | yes |
| Onboarded `projects/*/docker-compose` stacks | yes | no |
| Jenkins containers + volumes | yes | no |
| `reports/` contents | yes | no |
| `config/.env` | only with `--reset-env` | no |
| `config/pipeline.config.yml` | no | no |
| `projects/<name>/` source | no | no |

## Typical Workflows

### Soft reset (keep `.env` and pipeline config)

```bash
./pipeline.sh reset
./pipeline.sh validate
./pipeline.sh jenkins build
```

### Hard reset (default env + config preserved)

```bash
./pipeline.sh reset --reset-env
./pipeline.sh validate
```

### Teardown only (no Jenkins restart)

```bash
./pipeline.sh clean
# later:
./pipeline.sh setup
```

### Re-seed onboarded project after Jenkins wipe

```bash
./pipeline.sh reset
./pipeline.sh jenkins seed my-app
./pipeline.sh jenkins build my-app
```

## Prerequisites

- Docker or Podman daemon running
- Run from repository root
- Confirm with user before `--reset-env` (local secrets are backed up to `config/.env.bak.*`)

## Verification

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
curl -sf http://localhost:8080/login   # after reset
```

## Troubleshooting

| Symptom | Action |
|---------|--------|
| Port still in use | `docker ps` / `podman ps`; remove stale containers manually |
| Jenkins slow after reset | `./pipeline.sh jenkins logs` — first boot can take 2–3 minutes |
| Onboarded job missing | `./pipeline.sh jenkins seed <name>` |
| Wrong project in pipeline | Check `PROJECT_NAME` in `config/.env` |
