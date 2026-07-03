# First-Time Setup (Cursor)

> **Extends:** [01-first-time-setup.md](../universal/01-first-time-setup.md)  
> **Skills:** [pipeline-cli](../../skills/universal/pipeline-cli.md) · [jenkins-docker](../../skills/universal/jenkins-docker.md) · [shell-execution](../../skills/cursor/shell-execution.md) · [task-orchestration](../../skills/cursor/task-orchestration.md)

Cursor-specific workflow for bootstrapping the enterprise Jenkins CI/CD framework on a developer machine.

## When to Use This Playbook

- Fresh clone of the framework repo
- New team member onboarding to local Jenkins
- Resetting a broken local Jenkins stack

## AskQuestion — Project Config

Use **AskQuestion** before any Shell commands when config is unknown:

| Question | Maps to |
|----------|---------|
| Docker Jenkins or existing instance? | `JENKINS_MODE` in `config/.env` |
| Jenkins URL and agent secret (existing mode) | `JENKINS_URL`, `JENKINS_AGENT_SECRET` |
| Preferred Jenkins port | `JENKINS_PORT` |
| Docker registry org/namespace | `DOCKER_REGISTRY`, `PROJECT_NAMESPACE` |
| Admin credentials (local only) | `JENKINS_ADMIN_USER`, `JENKINS_ADMIN_PASSWORD` |

Skip AskQuestion only when `config/.env` already exists and the user confirms it is correct.

## CreatePlan — Before Implementation

Switch to **Plan mode** (CreatePlan) when:

- `JENKINS_MODE=existing` — agent connectivity, firewall, and credential mapping need a written plan
- Corporate proxy or custom Docker socket paths are involved
- Multiple developers share one Jenkins instance

For standard Docker-mode local setup, proceed directly to execution.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Infra | `shell` | Docker, `jenkins/` compose, port conflicts |
| Config | `explore` | `config/.env`, `pipeline.config.yml`, validation errors |
| Verify | `generalPurpose` | Post-setup smoke: Jenkins UI, seeded job |

Run **Infra** and **Config** in parallel after AskQuestion resolves. Launch **Verify** only after `./pipeline.sh setup` succeeds.

## Shell Commands (run via Shell tool)

Execute from repo root in order:

```bash
./pipeline.sh setup          # copy .env, start Jenkins, seed sample job
./pipeline.sh validate       # verify config YAML and env vars
./pipeline.sh jenkins logs   # tail logs if setup hangs (block_until_ms: 0)
```

For existing Jenkins:

```bash
# Edit config/.env first (JENKINS_MODE=existing, JENKINS_URL, JENKINS_AGENT_SECRET)
./pipeline.sh jenkins existing
./pipeline.sh validate
```

Optional shortcuts: `make setup`, `make validate`, `make jenkins-logs`.

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/pipeline-cli.md`.
2. **AskQuestion** for Jenkins mode and registry defaults.
3. **CreatePlan** if existing-Jenkins or non-standard networking.
4. Spawn parallel Task subagents (Infra + Config).
5. Run `./pipeline.sh setup` via Shell; retry with `jenkins logs` on failure.
6. Run `./pipeline.sh validate`; fix config before declaring done.
7. Confirm Jenkins UI at `http://localhost:${JENKINS_PORT:-8080}`.

## Success Criteria

- `./pipeline.sh validate` exits 0
- Jenkins login page responds
- Sample pipeline job visible in Jenkins
- `config/.env` exists and matches user answers

## Escalation

- Setup loops > 3 minutes → `./pipeline.sh jenkins logs`, check Docker daemon
- Port conflict → AskQuestion for alternate `JENKINS_PORT`, update `.env`, re-run `jenkins up`
- Deeper failures → [07-troubleshoot-pipeline.md](./07-troubleshoot-pipeline.md)
