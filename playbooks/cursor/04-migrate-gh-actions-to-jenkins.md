# Migrate GitHub Actions → Jenkins (Cursor)

> **Extends:** [04-migrate-gh-actions-to-jenkins.md](../universal/04-migrate-gh-actions-to-jenkins.md)  
> **Skills:** [gh-actions-mapping](../../skills/universal/gh-actions-mapping.md) · [jenkins-stages](../../skills/universal/jenkins-stages.md) · [task-orchestration](../../skills/cursor/task-orchestration.md) · [shell-execution](../../skills/cursor/shell-execution.md)

Cursor-specific workflow for translating GitHub Actions workflows into the enterprise Jenkins pipeline.

## When to Use This Playbook

- Deprecating `.github/workflows/*.yml` in favor of Jenkins
- Unifying polyglot repos under the shared `pipeline/Jenkinsfile`
- Enterprise mandate to run builds on self-hosted Jenkins

## AskQuestion — Project Config

| Question | Migration impact |
|----------|------------------|
| Which workflow files to migrate? | Scope of mapping |
| GH secrets → Jenkins credentials mapping | `config/.env`, credential IDs |
| Self-hosted runners vs GitHub-hosted features | Agent labels, tool installation |
| Container registry (GHCR, ECR, etc.) | `DOCKER_REGISTRY`, `package` stage |
| Branch/tag triggers | Multibranch or webhook config (document only) |
| Environments with protection rules | `deploy_prod.require_approval` |
| Actions unique to GH (Dependabot, Pages) | Out of scope — note alternatives |

## CreatePlan — Before Implementation

**Always CreatePlan.** Produce a mapping table:

| GH Actions job/step | Framework stage | Notes |
|--------------------|-----------------|-------|
| `actions/checkout` | `checkout` | Built-in SCM |
| `docker/build-push-action` | `build` + `package` | Split build and push |
| `pytest` / `npm test` | `unit_tests` | Tool fields in config |
| `sonarqube-scan` | `code_quality` | `SONAR_*` env vars |
| `deploy-*` | `deploy_dev` / `deploy_staging` / `deploy_prod` | Per environment |

Include phased rollout: disable GH workflows only after Jenkins parity is verified.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Workflow parser | `explore` | One subagent **per workflow file** |
| Stage mapper | `generalPurpose` | Map jobs → `pipeline.config.yml` toggles |
| Secret auditor | `explore` | GH secrets vs `.env.example` gaps |
| Validator | `shell` | `validate` + `pipeline dry-run` |

Launch **Workflow parser** subagents **in parallel** (one per `.yml` file). After all return, run **Stage mapper**, then **Secret auditor**, then **Validator**.

## Shell Commands (run via Shell tool)

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh test unit              # parity check for test jobs
./pipeline.sh test integration       # if integration workflow existed
./pipeline.sh test e2e               # if Playwright/Cypress workflow existed
```

Local Jenkins verification after setup:

```bash
./pipeline.sh setup                  # if Jenkins not running
./pipeline.sh jenkins logs           # monitor first migrated build
```

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/gh-actions-mapping.md`.
2. **AskQuestion** for workflow scope and secrets inventory.
3. **CreatePlan** with full job→stage mapping; user approves.
4. Parallel Task: one **Workflow parser** per GH workflow file.
5. Update `pipeline.config.yml` — prefer enabling existing stages over new Groovy.
6. Add missing stage modules only when no framework stage fits ([03-add-pipeline-stage.md](./03-add-pipeline-stage.md)).
7. Translate secrets to `config/.env` + Jenkins credential store (document IDs).
8. Shell: validate → dry-run → relevant `test *` commands.
9. Mark GH workflows `workflow_dispatch` only or delete in a follow-up PR.

## Common Pitfalls

- `actions/cache` — replicate via Jenkins job workspace or Docker layer cache
- Matrix builds — use parallel stages or multiple config profiles
- `GITHUB_TOKEN` permissions — map to `DOCKER_REGISTRY_TOKEN`, `GIT_CREDENTIALS_ID`
- Reusable workflows — inline logic into stage modules or shared lib vars

## Success Criteria

- Every migrated GH job has a Jenkins stage equivalent or documented waiver
- `./pipeline.sh pipeline dry-run` passes
- Local test commands reproduce GH test results
- Secrets documented in `.env.example` without values
- Plan includes GH workflow decommission date

## Escalation

- Reverse migration needed → [05-migrate-jenkins-to-gh-actions.md](./05-migrate-jenkins-to-gh-actions.md)
- Runtime failures → [07-troubleshoot-pipeline.md](./07-troubleshoot-pipeline.md)
