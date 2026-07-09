# Troubleshoot Pipeline (Cursor)

> **Extends:** [07-troubleshoot-pipeline.md](../universal/07-troubleshoot-pipeline.md)  
> **Skills:** [pipeline-cli](../../skills/universal/pipeline-cli.md) · [jenkins-stages](../../skills/universal/jenkins-stages.md) · [task-orchestration](../../skills/cursor/task-orchestration.md) · [shell-execution](../../skills/cursor/shell-execution.md)

Cursor-specific workflow for diagnosing failures in the enterprise Jenkins CI/CD pipeline.

## When to Use This Playbook

- Jenkins build failed at a specific stage
- `./pipeline.sh validate` or `pipeline dry-run` errors
- Local tests pass but Jenkins build fails (or vice versa)
- Docker, registry, or credential issues

## AskQuestion — Project Config

| Question | Why it matters |
|----------|----------------|
| Failed stage name (from Jenkins UI) | Targets the right `pipeline/stages/*.groovy` |
| Local vs Jenkins-only failure? | Separates env drift from code bugs |
| Recent config or stage changes? | Narrows git diff scope |
| Jenkins mode (docker / existing) | Chooses log and agent commands |
| Error snippet or build URL | Seeds subagent context |

If the user pastes a Jenkins console log, skip redundant questions.

## CreatePlan — Before Implementation

Use **CreatePlan** when:

- Multiple stages fail intermittently (flaky tests, race conditions)
- Root cause spans config + Groovy + infrastructure
- Proposed fix adds a new stage or changes deploy strategy

For single-stage, obvious errors (missing env var, typo in config), fix directly.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Config checker | `shell` | `./pipeline.sh validate` |
| Stage debugger | `explore` | One subagent **per failed stage** |
| Infra debugger | `shell` | Jenkins logs, Docker, registry auth |
| Local repro | `shell` | `./pipeline.sh test *` matching failed stage |

Spawn **Config checker** first. If validate passes, launch **Stage debugger** subagents **in parallel** — one per failed stage. Add **Infra debugger** when errors mention Docker, agent, or credentials.

Stage key → local repro command:

| Stage | Shell repro |
|-------|-------------|
| `unit_tests` | `./pipeline.sh test unit` |
| `integration` | `./pipeline.sh test integration` |
| `e2e_tests` | `./pipeline.sh sample run` then `./pipeline.sh test e2e` |
| `build` / `deploy_*` | `./pipeline.sh sample run` + inspect Docker |

## Shell Commands (run via Shell tool)

```bash
./pipeline.sh validate && ./pipeline.sh pipeline dry-run
./pipeline.sh jenkins logs          # block_until_ms: 0 for streaming
./pipeline.sh test unit             # or: test integration, sample run && test e2e
./pipeline.sh jenkins down && ./pipeline.sh jenkins up
./pipeline.sh reset                 # full clean + fresh Jenkins — AskQuestion first
./pipeline.sh clean                 # teardown only
```

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/jenkins-stages.md`.
2. **AskQuestion** for failed stage(s) and error context.
3. Shell: `validate` → `pipeline dry-run` (baseline).
4. **CreatePlan** if multi-stage or infra-wide failure.
5. Parallel Task: **Stage debugger** per failed stage — read matching `pipeline/stages/NN-*.groovy` and `pipeline.config.yml` entry.
6. Shell: local repro commands from mapping table.
7. Apply minimal fix; re-run dry-run and local repro.
8. If Jenkins-only: **Infra debugger** on `jenkins logs`, agent connectivity, credential IDs.
9. Confirm fix with user before `jenkins down` / full reset.

## Success Criteria

- `./pipeline.sh validate` and `pipeline dry-run` pass; local repro for failed stage passes
- Jenkins rebuild succeeds (user confirms); fix is minimal

Common fixes: missing `config/` at job root, `DOCKER_REGISTRY_TOKEN` / Jenkins creds, `SONAR_TOKEN`, E2E without `deploy_dev`.

## Escalation

Setup → [01-first-time-setup.md](./01-first-time-setup.md) · Stage bugs → [03-add-pipeline-stage.md](./03-add-pipeline-stage.md) · Local E2E → [06-run-sample-e2e.md](./06-run-sample-e2e.md)
