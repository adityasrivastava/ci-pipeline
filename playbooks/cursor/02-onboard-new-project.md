# Onboard New Project (Cursor)

> **Extends:** [02-onboard-new-project.md](../universal/02-onboard-new-project.md)  
> **Skills:** [SKILL-onboard-project](../../skills/cursor/SKILL-onboard-project.md) · [pipeline-config](../../skills/universal/pipeline-config.md) · [stage-toggles](../../skills/universal/stage-toggles.md) · [task-orchestration](../../skills/cursor/task-orchestration.md)

Cursor-specific workflow for wiring a new application under `projects/<name>/`.

## When to Use This Playbook

- Adding a new app under `projects/<name>/`
- Copying from `projects/_template/` or an existing codebase
- Tuning stage enablement for a team's maturity level

## AskQuestion — Project Config

Gather answers **before** editing files:

| Question | Config target |
|----------|---------------|
| Project name | `project.name`, `PROJECT_NAME` |
| Folder | `projects/<name>/` |
| Language stack | `project.language` |
| Services to build | `stages.build.services` |
| Registry | `DOCKER_REGISTRY` |
| Day-one stages | `stages.*.enabled` |
| Seed Jenkins now? | `./pipeline.sh jenkins seed` |

Use defaults from `config/pipeline.config.yml` when the user says "match demo."

## CreatePlan — Before Implementation

**Always CreatePlan** when:

- Polyglot repo with 3+ services
- Regulated workload (DAST, image signing, prod approval)
- Custom deploy method (not `docker-compose`)

Plan should include:

1. **Project path** — `projects/<name>/`
2. **Service map** — subfolder per `stages.build.services` entry, each with `Dockerfile`
3. **Required files** — `tests/` per service, project-root `docker-compose.yml` if deploy stages use compose
4. **docker-compose scope** — confirm `projects/<name>/docker-compose.yml` (app) vs `jenkins/docker-compose.yml` (CI)
5. **Enabled stages** — day-one profile vs full stack
6. **Config changes** — `pipeline.config.yml`, `config/.env`, env vars

## Required project structure

```
projects/<name>/
├── docker-compose.yml       # per-project — deploys THIS app only
└── <service>/               # one folder per stages.build.services
    ├── Dockerfile
    ├── requirements.txt     # Python unit tests
    └── tests/
```

| Stage | Required in project folder |
|-------|---------------------------|
| build | `<service>/Dockerfile` with test `RUN` step (language-agnostic) |
| unit_tests | Legacy only — prefer tests in Dockerfile; keep `unit_tests.enabled: false` |
| deploy_dev | `docker-compose.yml` when `method: docker-compose` |
| e2e_tests | `ui/e2e/` (if enabled) |

Full reference: [projects/README.md](../../projects/README.md).

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Repo scout | `explore` | Scan `projects/<name>/` for Dockerfiles, tests, CI files |
| Config author | `generalPurpose` | Edit `pipeline.config.yml` and `.env` |
| Validator | `shell` | `onboard`, `validate`, `dry-run` |

Spawn **Repo scout** first. Then **Config author** and **Validator** in parallel.

## Shell Commands (run via Shell tool)

```bash
./pipeline.sh onboard <name> --from-template
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

## Cursor Execution Flow

1. Read [SKILL-onboard-project.md](../../skills/cursor/SKILL-onboard-project.md).
2. **AskQuestion** for project metadata and stage toggles.
3. **CreatePlan** for complex projects; get user approval.
4. Task: **Repo scout** maps services → `stages.build.services`.
5. Create `projects/<name>/` and edit `config/pipeline.config.yml` + `.env`.
6. Shell: `onboard` or `validate` → `dry-run` → optional `jenkins seed` + `build`.
7. Document enabled stages in `projects/<name>/README.md`.

## Key Files

- `projects/<name>/` — application code
- `projects/_template/` — scaffold
- `config/pipeline.config.yml` — `project.root: projects/<name>`
- `config/.env` — `PROJECT_ROOT=projects/<name>`
- `pipeline/Jenkinsfile.local` — local Jenkins (no Git)

## Success Criteria

- `./pipeline.sh validate` and `./pipeline.sh pipeline dry-run` pass
- `project.root` is `projects/<name>`
- Each `stages.build.services` entry has a matching subfolder + `Dockerfile`
- Project has its own `docker-compose.yml` if deploy stages use compose
- Only intended stages show `enabled: true`
- Jenkins job seeded (if requested)

## Escalation

- New stage behavior → [03-add-pipeline-stage.md](./03-add-pipeline-stage.md)
- GitHub Actions migration → [04-migrate-gh-actions-to-jenkins.md](./04-migrate-gh-actions-to-jenkins.md)
- Cursor Automation → [docs/CURSOR-AUTOMATION-ONBOARD.md](../../docs/CURSOR-AUTOMATION-ONBOARD.md)
