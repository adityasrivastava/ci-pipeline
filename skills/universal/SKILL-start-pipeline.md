## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Start Pipeline (Local Dev)

Use this skill to bring the local CI/CD environment online: Jenkins controller, seeded jobs, and optional app stacks.

**Related:** [pipeline-cli.md](pipeline-cli.md), [jenkins-docker.md](jenkins-docker.md), [SKILL-clean-teardown.md](SKILL-clean-teardown.md), [playbooks/universal/01-first-time-setup.md](../../playbooks/universal/01-first-time-setup.md).

## When to Use

- Fresh clone — no `config/.env` yet
- After `/clean-teardown` or `./pipeline.sh reset` (Jenkins already up; may need re-seed)
- Daily dev — Jenkins was stopped with `jenkins down` or machine rebooted
- Running sample stack or demo API for local testing

## Commands

| Goal | Command |
|------|---------|
| First-time bootstrap | `./pipeline.sh setup` |
| Start Jenkins + seed demo job | `./pipeline.sh start` |
| Jenkins only (same as start) | `./pipeline.sh start jenkins` |
| Start demo/onboarded app | `./pipeline.sh start apps` |
| Start polyglot sample stack | `./pipeline.sh start sample` |
| Jenkins without re-seeding env copy | `./pipeline.sh jenkins up` |
| Connect to existing Jenkins | `./pipeline.sh jenkins existing` |
| Seed onboarded job | `./pipeline.sh jenkins seed <name>` |
| Trigger build | `./pipeline.sh jenkins build <name>` |

## setup vs start

| | `setup` | `start` |
|---|---------|---------|
| Creates `config/.env` if missing | yes | no (uses existing) |
| Starts Jenkins | yes | yes |
| Seeds demo job | yes | yes |
| Preserves Jenkins volumes/data | yes | yes |

Use **`setup`** on first clone. Use **`start`** when restarting after `jenkins down` or reboot.

Use **`reset`** (not start) when Jenkins data is corrupt — see [SKILL-clean-teardown.md](SKILL-clean-teardown.md).

## Typical Workflows

### Fresh clone

```bash
./pipeline.sh setup
./pipeline.sh validate
open http://localhost:8080
```

### After clean-teardown / reset

```bash
# reset already runs setup; only re-seed onboarded project if needed:
./pipeline.sh jenkins seed my-app
./pipeline.sh validate
```

### Daily restart

```bash
./pipeline.sh start
./pipeline.sh jenkins seed my-app   # if job was wiped
```

### Jenkins + sample stack for E2E

```bash
./pipeline.sh start
./pipeline.sh sample run
./pipeline.sh test e2e
```

### Apps only (Jenkins already running)

```bash
./pipeline.sh start apps
# or
./pipeline.sh demo run
```

## Prerequisites

- Docker or Podman daemon running
- Run from repository root
- For `jenkins existing`: set `JENKINS_MODE`, `JENKINS_URL`, `JENKINS_AGENT_SECRET` in `config/.env`

## Verification

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
curl -sf http://localhost:8080/login
```

## Troubleshooting

| Symptom | Action |
|---------|--------|
| Jenkins not ready after 3 min | `./pipeline.sh jenkins logs` |
| Port 8080 in use | Change `JENKINS_PORT` in `.env`, re-run `start` |
| Job missing after restart | `./pipeline.sh jenkins seed <name>` |
| Wrong project in pipeline | Check `project.name` in `pipeline.config.yml` |
| Corrupt Jenkins state | `./pipeline.sh reset` |
