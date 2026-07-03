# Onboard New Project (Cursor)

> **Extends:** [02-onboard-new-project.md](../universal/02-onboard-new-project.md)  
> **Skills:** [pipeline-config](../../skills/universal/pipeline-config.md) · [stage-toggles](../../skills/universal/stage-toggles.md) · [project-onboarding](../../skills/cursor/project-onboarding.md) · [task-orchestration](../../skills/cursor/task-orchestration.md)

Cursor-specific workflow for wiring a new application into the enterprise pipeline framework.

## When to Use This Playbook

- Adding a new microservice or monorepo to the framework
- Forking `sample-project/` as a template
- Tuning stage enablement for a team's maturity level

## AskQuestion — Project Config

Gather answers **before** editing files:

| Question | Config target |
|----------|---------------|
| Project name and namespace | `project.name`, `PROJECT_NAME`, `PROJECT_NAMESPACE` |
| Language stack (polyglot, Python, Node, etc.) | `project.language`, stage tool fields |
| Services to build (list) | `stages.build.services` |
| Registry and image signing | `DOCKER_REGISTRY`, `stages.package.sign_images` |
| Environments needed (dev/staging/prod) | `deploy_*` stage `enabled` flags |
| Security gates (SonarQube, DAST, Trivy severity) | `code_quality`, `security_scan`, `dast` |
| Notification channels | `stages.notify.channels` |
| Approval required for prod? | `stages.deploy_prod.require_approval` |

Use defaults from `config/pipeline.config.yml` and `config/.env.example` when the user says "match sample-project."

## CreatePlan — Before Implementation

**Always CreatePlan** when:

- Polyglot repo with 3+ services
- Regulated workload (DAST, image signing, prod approval)
- Custom deploy method (not `docker-compose`)
- Migrating from an existing CI tool in the same session

Plan should list: services map, enabled stages, env vars to add, Jenkinsfile location.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Repo scout | `explore` | Discover Dockerfiles, test runners, existing CI files |
| Config author | `generalPurpose` | Edit `pipeline.config.yml` and `.env` |
| Jenkinsfile | `generalPurpose` | Project `Jenkinsfile` delegating to `pipeline/Jenkinsfile` |
| Validator | `shell` | Run validate + dry-run |

Spawn **Repo scout** first. Once structure is known, run **Config author** and **Jenkinsfile** in parallel, then **Validator**.

## Shell Commands (run via Shell tool)

```bash
./pipeline.sh validate           # after config edits
./pipeline.sh pipeline dry-run   # Jenkinsfile + stage file integrity
./pipeline.sh test unit          # if unit_tests enabled and tests exist locally
```

For a local stack smoke test:

```bash
./pipeline.sh sample run         # only when using sample-project template
./pipeline.sh test integration
```

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/pipeline-config.md`.
2. **AskQuestion** for project metadata and stage toggles.
3. **CreatePlan** for complex or regulated projects; get user approval.
4. Task: **Repo scout** maps services → `stages.build.services`.
5. Edit `config/pipeline.config.yml` and `config/.env` (never commit secrets).
6. Add project `Jenkinsfile` (see `sample-project/Jenkinsfile` pattern).
7. Shell: `validate` → `pipeline dry-run` → optional `test unit`.
8. Document any disabled stages and rationale in project README.

## Key Files

- `config/pipeline.config.yml` — stage enablement and tool config
- `config/.env` — secrets and environment-specific values
- `<project>/Jenkinsfile` — loads shared `pipeline/Jenkinsfile`
- `pipeline/stages/*.groovy` — shared stage implementations (rarely forked)

## Success Criteria

- `./pipeline.sh validate` and `./pipeline.sh pipeline dry-run` pass
- `project.name` matches Jenkins job expectations
- Only intended stages show `enabled: true`
- Project README documents how to trigger the pipeline

## Escalation

- New stage behavior needed → [03-add-pipeline-stage.md](./03-add-pipeline-stage.md)
- Replacing GitHub Actions → [04-migrate-gh-actions-to-jenkins.md](./04-migrate-gh-actions-to-jenkins.md)
