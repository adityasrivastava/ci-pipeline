# 07 — Troubleshoot Pipeline Failures

Systematic diagnosis for Jenkins builds, CLI commands, and configuration mismatches.

## Prerequisites

- Failing build # or local command output
- Access to `config/.env` and `pipeline.config.yml`
- Docker and Jenkins logs
- [01-first-time-setup](01-first-time-setup.md) for baseline health

## Questions to answer

| Question | Skill |
|----------|-------|
| One stage or whole pipeline? | [jenkins-stage-debug](../skills/jenkins-stage-debug.md) |
| Config vs code regression? | [config-diff](../skills/config-diff.md) |
| Agent/environment issue? | [jenkins-agent-debug](../skills/jenkins-agent-debug.md) |
| Local reproduce path? | [local-repro](../skills/local-repro.md) |

## Steps

```mermaid
flowchart TD
  F[Failure] --> V[./pipeline.sh validate]
  V --> L{Local repro?}
  L -->|Yes| S[Isolate stage]
  L -->|No| J[jenkins logs]
  S --> R[Fix + rebuild]
  J --> R
```

### 1. Capture context (manual)

Record branch, commit, build #, first red stage, last 50 lines of console output.

### 2. Baseline checks

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

### 3. Reproduce locally

| Stage | Command |
|-------|---------|
| Unit Tests | `./pipeline.sh test unit` |
| Integration | `./pipeline.sh test integration` |
| E2E | `sample run` + `test e2e` |
| Build | `cd sample-project && docker compose build` |

Local pass + Jenkins fail → agent, credentials, or path issue.

### 4. Jenkins logs (manual)

```bash
./pipeline.sh jenkins logs
```

Search console for `ERROR`, exit codes, `Stage file not found`.

### 5. Bisect with config (manual)

Disable downstream stages (`enabled: false`) to isolate failure.

### 6. Reset environment

```bash
./pipeline.sh reset                 # full clean + fresh Jenkins
./pipeline.sh reset --reset-env     # also reset config/.env
./pipeline.sh clean                 # teardown only (no setup)
```

## Verification

- `validate` and `pipeline dry-run` pass
- Failed stage passes locally in isolation
- Full Jenkins build green on fix commit

## Troubleshooting

| Symptom | Cause | Action |
|---------|-------|--------|
| `isStageEnabled` always true | Config missing from workspace | Include `config/` in checkout |
| Groovy evaluate error | Bad `pipeline/stages/*.groovy` | Minimal `echo` test |
| Intermittent E2E | Deploy race | Health wait in `09-e2e-tests.groovy` |
| Docker daemon error | Agent socket | Check `jenkins/docker-compose.yml` |
| Sonar gate failed | Quality gate / token | Verify `SONAR_TOKEN` |
| Build timeout 60m | `options.timeout` | Increase or split stages |
| `./pipeline.sh` not found | Wrong cwd | Run from repo root |

**Escalation:** diff last green vs red build; Jenkins **Replay** for Groovy-only fixes; attach `reports/` artifacts.

See also [03-add-pipeline-stage](03-add-pipeline-stage.md), [06-run-sample-e2e](06-run-sample-e2e.md).
