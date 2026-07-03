# Enterprise CI/CD Pipeline Playbooks

Step-by-step guides for operating the Jenkins-based enterprise pipeline framework. Each playbook mixes manual decisions with `./pipeline.sh` CLI commands.

## Layout

```
playbooks/
├── README.md                 # This file
├── universal/                # Framework-wide procedures (any project)
│   ├── 01-first-time-setup.md
│   ├── 02-onboard-new-project.md
│   ├── 03-add-pipeline-stage.md
│   ├── 04-migrate-gh-actions-to-jenkins.md
│   ├── 05-migrate-jenkins-to-gh-actions.md
│   ├── 06-run-sample-e2e.md
│   └── 07-troubleshoot-pipeline.md
└── skills/                   # Companion skills for AI-assisted workflows
```

## Quick reference

| Playbook | When to use |
|----------|-------------|
| [01-first-time-setup](universal/01-first-time-setup.md) | New machine or fresh clone |
| [02-onboard-new-project](universal/02-onboard-new-project.md) | Add a repo to the shared pipeline |
| [03-add-pipeline-stage](universal/03-add-pipeline-stage.md) | Extend the stage library |
| [04-migrate-gh-actions-to-jenkins](universal/04-migrate-gh-actions-to-jenkins.md) | Move from GitHub Actions |
| [05-migrate-jenkins-to-gh-actions](universal/05-migrate-jenkins-to-gh-actions.md) | Move to GitHub Actions |
| [06-run-sample-e2e](universal/06-run-sample-e2e.md) | Validate Playwright E2E locally |
| [07-troubleshoot-pipeline](universal/07-troubleshoot-pipeline.md) | Diagnose failures |

## CLI overview

All playbooks use `./pipeline.sh` from the repository root:

```bash
./pipeline.sh setup              # First-time Jenkins + config
./pipeline.sh validate           # Check config/.env and pipeline.config.yml
./pipeline.sh jenkins up|down    # Docker Jenkins lifecycle
./pipeline.sh sample run|stop    # Sample polyglot stack
./pipeline.sh test unit|e2e      # Local test execution
./pipeline.sh pipeline dry-run   # Validate Jenkinsfile + stages
```

Optional Makefile shortcuts (`make setup`, `make test-e2e`, etc.) delegate to the same commands.

## Configuration

| File | Purpose |
|------|---------|
| `config/.env` | Secrets, ports, registry, Jenkins mode |
| `config/pipeline.config.yml` | Per-project stage enable/disable and tooling |
| `pipeline/Jenkinsfile` | Shared orchestrator |
| `pipeline/stages/*.groovy` | Modular stage implementations |

## Sample project

The reference stack under `sample-project/` includes:

- **api-users** / **api-products** — Python FastAPI microservices (pytest)
- **ui** — Angular frontend (Jest unit tests)
- **ui/e2e** — Playwright browser tests

Use playbooks 01 and 06 to bring up Jenkins and run the full E2E path locally before onboarding production repos.

## Skills

Each playbook's **Questions to answer** section links to companion skills in `skills/`. Load the relevant skill in Cursor when you need deeper context for configuration decisions or migration mapping.
