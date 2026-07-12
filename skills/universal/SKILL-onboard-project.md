## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Onboard Project into Jenkins Pipeline

Use this skill when onboarding an existing application into the enterprise Jenkins CI/CD framework. Projects live under `projects/<name>/`.

**Related skills:** [SKILL-setup-questions.md](SKILL-setup-questions.md) (questionnaire), [playbooks/universal/02-onboard-new-project.md](../../playbooks/universal/02-onboard-new-project.md) (workflow).

## When to Use

- Adding a new app under `projects/<name>/`
- Switching the active pipeline from demo-project to a user project
- Re-validating config after project structure changes

## Project Location Convention

| Key | Value | Example |
|-----|-------|---------|
| Folder | `projects/<name>/` | `projects/billing-api/` |
| `project.name` | short name | `billing-api` |
| `project.root` | full path from repo root | `projects/billing-api` |
| `PROJECT_NAME` | same as `project.name` | `billing-api` |
| `PROJECT_ROOT` | same as `project.root` | `projects/billing-api` |

Built-in demos (`demo-project/`, `sample-project/`) stay at repo root and are not moved into `projects/`.

## Quick Start (CLI)

```bash
cp -r projects/_template projects/my-app
# edit projects/my-app/ with your code
./pipeline.sh onboard my-app --seed --build
```

## Onboarding Workflow

### 1. Collect answers

Use [SKILL-setup-questions.md](SKILL-setup-questions.md) before editing files:

- Project name, language, services
- Registry (`DOCKER_REGISTRY`)
- Stages to enable on day one
- Jenkins mode (Docker vs existing)

### 2. Prepare project folder

```bash
cp -r projects/_template projects/<name>
# or copy your existing app into projects/<name>/
```

Ensure each service in `stages.build.services` has a Dockerfile (e.g. `api/Dockerfile`).

**Minimum layout:**

```
projects/<name>/
├── docker-compose.yml       # per-project app deploy (not jenkins/docker-compose.yml)
└── api/
    ├── Dockerfile
    ├── requirements.txt
    └── tests/
```

See [projects/README.md](../../projects/README.md) for multi-service layouts and stage requirements.

### 3. Update configuration

**`projects/<name>/pipeline.config.yml`** (created automatically by `./pipeline.sh onboard`):

```yaml
project:
  name: my-app
  root: projects/my-app
  language: python

stages:
  checkout:      { enabled: false }
  build:         { enabled: true, services: [api] }
  unit_tests:    { enabled: false }
  code_quality:  { enabled: false }
  security_scan: { enabled: false }
  package:       { enabled: false }
  deploy_dev:    { enabled: true, method: docker-compose }
  deploy_prod:   { enabled: false }
```

Each Jenkins job reads its own config via `JOB_NAME` → `projects/<name>/pipeline.config.yml`.
The global `config/pipeline.config.yml` is only a fallback for repo-root demos (`demo-project`, `sample-project`).

**`config/.env`:**

```bash
PROJECT_NAME=my-app
PROJECT_ROOT=projects/my-app
```

### 4. Validate

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

### 5. Jenkins (local Docker mode)

```bash
./pipeline.sh jenkins seed my-app
./pipeline.sh jenkins build my-app
```

Open: `http://localhost:8080/job/my-app/`

## Day-One Stage Profile

Enable the minimum for a fast first build:

| Stage | Enabled | Notes |
|-------|---------|-------|
| build | yes | Docker build + unit tests in Dockerfile `RUN` (`run_tests_in_dockerfile: true`) |
| unit_tests | no | Legacy host-side pytest/Jest — disabled by default |
| deploy_dev | yes | docker-compose default |
| checkout | no | local Jenkins demo skips SCM |
| code_quality | no | enable later |
| security_scan | no | enable later |
| package | no | enable when registry ready |
| deploy_prod | no | enable with approval when ready |

## Checklist

```
- [ ] Project code in projects/<name>/
- [ ] Dockerfile per build service with test `RUN` step (language-agnostic)
- [ ] tests/ sources referenced in Dockerfile (executed at build time)
- [ ] projects/<name>/docker-compose.yml if deploy uses compose
- [ ] projects/<name>/pipeline.config.yml with stage toggles
- [ ] config/.env: PROJECT_NAME + PROJECT_ROOT (for local CLI)
- [ ] ./pipeline.sh validate passes
- [ ] ./pipeline.sh pipeline dry-run passes
- [ ] Jenkins job seeded and first build succeeds
```

## Cursor Automation (repeat runs)

For hands-off re-validation after config or `projects/**` changes, use the prompt in [docs/CURSOR-AUTOMATION-ONBOARD.md](../../docs/CURSOR-AUTOMATION-ONBOARD.md).

## Escalation

| Need | Skill |
|------|-------|
| Enable security | [SKILL-security-scan.md](SKILL-security-scan.md) |
| Enable E2E | [SKILL-e2e-playwright.md](SKILL-e2e-playwright.md) |
| Add stage | [SKILL-add-stage.md](SKILL-add-stage.md) |
| Migrate from GHA | [SKILL-gh-actions-to-jenkins.md](SKILL-gh-actions-to-jenkins.md) |
