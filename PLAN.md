---
name: Enterprise CD Pipeline
overview: Modular Jenkins-in-Docker CI/CD framework with pluggable stages, projects/ onboarding, language-agnostic Dockerfile tests, and reference app imported-project (Flask).
todos:
  - id: config-env
    content: Create config/.env.example and config/pipeline.config.yml with all externalized settings and stage toggles
    status: pending
  - id: jenkins-docker
    content: Create jenkins/Dockerfile, docker-compose.yml, docker-compose.existing.yml, and casc/jenkins.yml (JCasC) for zero-touch setup
    status: pending
  - id: jenkinsfile-orchestrator
    content: Create pipeline/Jenkinsfile orchestrator that reads pipeline.config.yml and conditionally loads each stage groovy file
    status: pending
  - id: stage-files
    content: Create all 14 pipeline/stages/*.groovy files (checkout through notify) each independently togglable
    status: pending
  - id: skill-files
    content: "Create dual skills: skills/universal/ (plain markdown for any AI - Copilot, Claude Code, ChatGPT) and skills/cursor/ (Cursor-optimised with Task tool, subagents, AskQuestion hooks). 7 topics each: setup-questions, gh-actions-to-jenkins, jenkins-to-gh-actions, add-stage, upgrade-stage, security-scan, e2e-playwright. Plus skills/README.md."
    status: pending
  - id: sample-project
    content: "Create sample-project: api-users (FastAPI), api-products (FastAPI), Angular UI, Playwright E2E tests, docker-compose.yml, and sample Jenkinsfile"
    status: pending
  - id: setup-script
    content: Implement setup as pipeline.sh setup command — copies .env.example, spins up Jenkins via docker compose, seeds sample job. No separate setup.sh needed.
    status: pending
  - id: commands-layer
    content: "Create dual command layer: pipeline.sh (primary, readable bash CLI) + Makefile (optional shortcuts delegating to pipeline.sh) + scripts/ helpers + docs/COMMANDS.md. Add .vscode/tasks.json and .cursor/ skill stubs."
    status: pending
  - id: playbooks
    content: Create playbooks/universal/ and playbooks/cursor/ for end-to-end workflows (first-time-setup, onboard-project, add-stage, migrate-gh-actions, run-e2e, troubleshoot). Each playbook links skills + commands in sequence.
    status: completed
  - id: docs
    content: Create README.md, docs/STARTUP-GUIDE.md, docs/STAGES.md, docs/COMMANDS.md, docs/PLAYBOOKS.md, docs/SUBAGENT-GUIDE.md with diagrams
    status: completed
isProject: false
---

# Enterprise CI/CD Pipeline Framework

## Architecture overview

```mermaid
flowchart TB
  subgraph entry [Entry Points]
    GH[GitHub / SCM]
    DEV[Developer]
  end

  subgraph jenkins_layer [Jenkins Layer]
    JK[Jenkins Controller\nDocker or existing]
    JA[Jenkins Agent\nDocker]
  end

  subgraph pipeline_core [Pipeline Core - Jenkinsfile]
    S0[Stage 0: Checkout]
    S1[Stage 1: Build]
    S2[Stage 2: Unit Tests]
    S3[Stage 3: Code Quality]
    S4[Stage 4: Security Scan]
    S5[Stage 5: Package & Push]
    S6[Stage 6: Deploy Dev]
    S7[Stage 7: Integration Tests]
    S8[Stage 8: Deploy Staging]
    S9[Stage 9: E2E Tests - Playwright]
    S10[Stage 10: DAST]
    S11[Stage 11: Deploy Prod]
    S12[Stage 12: Smoke Tests]
    S13[Stage 13: Notify]
  end

  subgraph config_layer [Config Layer]
    PC[pipeline.config.yml\nstages on/off + env]
    ENV[.env - ports, creds, registry]
  end

  subgraph skills_layer [Skills Layer]
    SK_U[skills/universal/\nPlain markdown - any AI]
    SK_C[skills/cursor/\nCursor Task + subagents]
  end

  subgraph sample [Sample Project]
    API1[api-users - Python FastAPI]
    API2[api-products - Python FastAPI]
    UI[Angular UI]
    E2E[Playwright E2E Tests]
  end

  GH -->|webhook| JK
  DEV -->|docker compose up| JK
  JK --> JA
  JA --> pipeline_core
  config_layer --> pipeline_core
  pipeline_core --> sample
  skills_layer -.->|guide subagent - Cursor optimised| pipeline_core
  skills_layer -.->|guide any AI assistant - universal| pipeline_core
```

## Current state — reference onboarding (`imported-project`)

The active `config/pipeline.config.yml` targets **`projects/imported-project/`** — a Flask web app onboarded via `/onboard-project`. This validates the full `projects/<name>/` workflow end-to-end.

| Stage | Enabled | Implementation |
|-------|---------|----------------|
| build | yes | `docker build ./web/`; Dockerfile `RUN pytest` gates the image |
| unit_tests | yes | `docker run` pytest in built image (`stages.unit_tests.docker_command`) |
| code_quality | yes | Semgrep `p/default` on project tree; SonarQube off by default |
| deploy_dev | yes | `docker compose up` at `projects/imported-project/` |

```bash
./pipeline.sh jenkins build imported-project
# → http://localhost:8080/job/imported-project/
# → http://localhost:5000 (after deploy_dev)
```

**Day-one profile (with tests):** `build` + `unit_tests` + `code_quality` + `deploy_dev`.

**Day-one profile (no tests):** `build` + `deploy_dev` with `project.tests.enabled: false` — see `config/pipeline.config.no-tests.example.yml`.

## Repository structure

```
ci-pipeline/
├── README.md                          # Main entry point
├── PLAN.md                            # This plan as persisted doc
├── pipeline.sh                        # Primary CLI entry point (simple, readable)
├── Makefile                           # Optional shortcuts — delegates to pipeline.sh
├── scripts/                           # Shared shell helpers called by pipeline.sh
│   ├── setup-jenkins.sh
│   ├── validate-config.sh
│   ├── run-e2e.sh
│   └── seed-sample-job.sh
├── config/
│   ├── pipeline.config.yml            # Active profile (imported-project)
│   ├── pipeline.config.full.yml       # Full polyglot demo profile
│   ├── pipeline.config.no-tests.example.yml
│   └── .env.example
├── jenkins/
│   ├── Dockerfile                     # Custom Jenkins image with plugins pre-installed
│   ├── docker-compose.yml             # Jenkins Controller + Agent
│   ├── docker-compose.existing.yml    # Adapter for existing Jenkins
│   └── casc/
│       └── jenkins.yml                # Jenkins Configuration as Code (JCasC)
├── pipeline/
│   ├── Jenkinsfile                    # Orchestrator - loads stages from stages.groovy
│   └── stages/
│       ├── 00-checkout.groovy
│       ├── 01-build.groovy
│       ├── 02-unit-tests.groovy
│       ├── 03-code-quality.groovy
│       ├── 04-security-scan.groovy
│       ├── 05-package.groovy
│       ├── 06-deploy-dev.groovy
│       ├── 07-integration-tests.groovy
│       ├── 08-deploy-staging.groovy
│       ├── 09-e2e-tests.groovy
│       ├── 10-dast.groovy
│       ├── 11-deploy-prod.groovy
│       ├── 12-smoke-tests.groovy
│       └── 13-notify.groovy
├── skills/
│   ├── README.md                      # Which skill to use and when
│   ├── universal/                     # Plain markdown — works with ANY AI assistant
│   │   ├── SKILL-setup-questions.md       # Questionnaire for new project onboarding
│   │   ├── SKILL-gh-actions-to-jenkins.md # Migrate GH Actions → Jenkins
│   │   ├── SKILL-jenkins-to-gh-actions.md # Migrate Jenkins → GH Actions
│   │   ├── SKILL-add-stage.md             # How to add a new pipeline stage
│   │   ├── SKILL-upgrade-stage.md         # How to upgrade an existing stage
│   │   ├── SKILL-security-scan.md         # Configure Trivy / OWASP ZAP / Semgrep
│   │   └── SKILL-e2e-playwright.md        # Set up or extend Playwright tests
│   └── cursor/                        # Cursor-optimised — uses Task tool + subagents
│       ├── SKILL-setup-questions.md       # Same skill with Cursor Task/AskQuestion hooks
│       ├── SKILL-gh-actions-to-jenkins.md
│       ├── SKILL-jenkins-to-gh-actions.md
│       ├── SKILL-add-stage.md             # Spawns focused subagent per stage
│       ├── SKILL-upgrade-stage.md
│       ├── SKILL-security-scan.md
│       └── SKILL-e2e-playwright.md
├── playbooks/                         # End-to-end workflows (skills + commands combined)
│   ├── README.md                      # Which playbook to use and when
│   ├── universal/                     # Step-by-step for any IDE / manual use
│   │   ├── 01-first-time-setup.md
│   │   ├── 02-onboard-new-project.md
│   │   ├── 03-add-pipeline-stage.md
│   │   ├── 04-migrate-gh-actions-to-jenkins.md
│   │   ├── 05-migrate-jenkins-to-gh-actions.md
│   │   ├── 06-run-sample-e2e.md
│   │   └── 07-troubleshoot-pipeline.md
│   └── cursor/                        # Cursor-optimised orchestration playbooks
│       ├── 01-first-time-setup.md     # Uses Task subagents + AskQuestion
│       ├── 02-onboard-new-project.md
│       ├── 03-add-pipeline-stage.md
│       ├── 04-migrate-gh-actions-to-jenkins.md
│       ├── 05-migrate-jenkins-to-gh-actions.md
│       ├── 06-run-sample-e2e.md
│       └── 07-troubleshoot-pipeline.md
├── .vscode/
│   └── tasks.json                     # VS Code task runner wrapping pipeline.sh
├── .cursor/
│   └── skills/                        # Project-level Cursor skill stubs → skills/cursor/
├── projects/                          # Onboarded applications (active CI targets)
│   ├── README.md
│   ├── _template/                     # Scaffold for new projects
│   └── imported-project/              # Reference Flask app (onboarded)
│       ├── docker-compose.yml
│       └── web/
│           ├── Dockerfile             # includes test RUN step
│           ├── app.py
│           └── tests/
├── sample-project/
│   ├── README.md                      # Sample project quick start
│   ├── docker-compose.yml             # Run all services locally
│   ├── api-users/
│   │   ├── Dockerfile
│   │   ├── app.py                     # FastAPI - /users endpoints
│   │   ├── requirements.txt
│   │   └── tests/
│   │       └── test_users.py
│   ├── api-products/
│   │   ├── Dockerfile
│   │   ├── app.py                     # FastAPI - /products endpoints
│   │   ├── requirements.txt
│   │   └── tests/
│   │       └── test_products.py
│   ├── ui/
│   │   ├── Dockerfile
│   │   ├── nginx.conf
│   │   ├── src/
│   │   └── e2e/
│   │       ├── playwright.config.ts
│   │       └── tests/
│   │           └── app.spec.ts
│   └── Jenkinsfile                    # Sample project uses the shared pipeline
└── docs/
    ├── STARTUP-GUIDE.md               # Step-by-step getting started
    ├── STAGES.md                      # Every stage: purpose, tools, toggle instructions
    ├── COMMANDS.md                    # All CLI + Makefile commands reference
    ├── PLAYBOOKS.md                   # Index of playbooks and when to use each
    ├── SUBAGENT-GUIDE.md              # How subagents generate / extend the pipeline
    └── diagrams/                      # PNG/SVG exports for docs
```

## Stage catalogue

Each stage file is independently loadable. The `pipeline.config.yml` controls them.

### Active profile (`imported-project`)

```yaml
project:
  name: imported-project
  root: projects/imported-project
  tests:
    enabled: true

stages:
  checkout:       { enabled: false }
  build:          { enabled: true, run_tests_in_dockerfile: true, services: [web] }
  unit_tests:     { enabled: true, docker_command: 'python -m pytest tests/ -v --tb=short' }
  code_quality:   { enabled: true, tools: [semgrep], sonarqube: { enabled: false } }
  security_scan:  { enabled: false }
  package:        { enabled: false }
  deploy_dev:     { enabled: true, method: docker-compose }
  deploy_prod:    { enabled: false }
```

### Full production profile (all stages)

```yaml
# pipeline.config.full.yml
stages:
  checkout:       { enabled: true }
  build:          { enabled: true }
  unit_tests:     { enabled: true }
  code_quality:   { enabled: true,  tool: sonarqube }
  security_scan:  { enabled: true,  tool: trivy }
  package:        { enabled: true,  registry: ghcr.io }
  deploy_dev:     { enabled: true }
  integration:    { enabled: false }
  deploy_staging: { enabled: true }
  e2e_tests:      { enabled: true,  tool: playwright }
  dast:           { enabled: false }
  deploy_prod:    { enabled: true,  strategy: rolling }
  smoke_tests:    { enabled: true }
  notify:         { enabled: true,  channel: slack }
```

## Unit testing strategy (language-agnostic)

**Default:** two-layer testing, both configurable per project.

| Layer | Stage | Config | How |
|-------|-------|--------|-----|
| **Build gate** | build | `stages.build.run_tests_in_dockerfile: true` | `RUN <test-command>` in Dockerfile; `docker build` fails fast |
| **Visible re-run** | unit_tests | `stages.unit_tests.enabled: true` | `docker run` on built image; `docker_command` or auto-detect |

### Disable tests (projects without a suite)

| Setting | Effect |
|---------|--------|
| `project.tests.enabled: false` | Master off — skips Unit Tests stage; no Dockerfile test `RUN` expected |
| `stages.unit_tests.enabled: false` | Skips Unit Tests stage only |
| `stages.build.run_tests_in_dockerfile: false` | Build images only — omit test `RUN` from Dockerfiles |

Example: `config/pipeline.config.no-tests.example.yml`

### Dockerfile RUN (Pattern 3)

- **Language-agnostic** — `pytest`, `go test`, `mvn test`, `npm test`, `cargo test`, …
- **No extra image** — same Dockerfile; no compose test service
- **Fail fast** — failed `RUN` aborts `docker build`; logs `[build] FAILED`
- **`.dockerignore`** — must not exclude `tests/` or test dependency files

Example (Python):

```dockerfile
COPY tests/ tests/
RUN echo "=== [unit-test] START ===" && \
    python -m pytest tests/ -v --tb=short && \
    echo "=== [unit-test] PASSED ==="
```

### Legacy host-side mode

Set `stages.build.run_tests_in_dockerfile: false` and run pytest/Jest on the Jenkins agent (`02-unit-tests.groovy` host branch).

## Code quality strategy

| Tool | Config | Default in imported-project |
|------|--------|----------------------------|
| **Semgrep** | `stages.code_quality.enabled: true` | On — `p/default` rules, `semgrep-report.json` |
| **SonarQube** | `stages.code_quality.sonarqube.enabled: true` | Off — requires `sonar-token` credential + `SONAR_HOST_URL` |

`03-code-quality.groovy` skips `withCredentials` when SonarQube is disabled to avoid missing-credential failures in local Jenkins.

## Tools used (all open source)

| Stage | Tool |
|---|---|
| SAST | Semgrep |
| Code quality | SonarQube Community |
| Dependency scan | OWASP Dependency-Check |
| Container scan | Trivy |
| DAST | OWASP ZAP |
| E2E | Playwright |
| Unit tests | Dockerfile `RUN` (any language) | Legacy: pytest, Jest |
| Secrets management | `.env` + Jenkins credentials store |
| Notifications | Slack webhook (open) |

## Jenkins setup — Docker vs existing

- **Docker (default):** `jenkins/docker-compose.yml` spins up controller + agent. All config is in `config/.env`.
- **Existing Jenkins:** `jenkins/docker-compose.existing.yml` only adds an agent sidecar. Point `JENKINS_URL` and credentials in `.env`.
- Jenkins image uses **JCasC** (`casc/jenkins.yml`) so zero manual UI setup.
- All ports, admin password, registry URL, Slack webhook are in `.env`.

## Externalized configuration

`config/.env.example` covers:
```
JENKINS_PORT=8080
JENKINS_AGENT_PORT=50000
JENKINS_ADMIN_USER=admin
JENKINS_ADMIN_PASSWORD=changeme
DOCKER_REGISTRY=ghcr.io/myorg
SONAR_HOST_URL=http://sonarqube:9000
SONAR_TOKEN=...
SLACK_WEBHOOK_URL=...
DEPLOY_ENV_DEV=dev
DEPLOY_ENV_STAGING=staging
DEPLOY_ENV_PROD=prod
```

## Skills vs Commands vs Playbooks

Three layers serve different purposes. All three are IDE-agnostic at the core; only the AI orchestration layer differs per IDE.

```mermaid
flowchart TB
  subgraph layer1 [Skills - AI instructions]
    SK[What should the AI generate or decide?]
  end

  subgraph layer2 [Commands - Executable ops]
    CMD[What shell/Makefile command to run?]
  end

  subgraph layer3 [Playbooks - End-to-end workflows]
    PB[What is the full sequence for a scenario?]
  end

  PB -->|references| SK
  PB -->|references| CMD
  SK -.->|AI generates files| Files[pipeline/stages/*.groovy\nconfig/*.yml]
  CMD -->|runs| Infra[Jenkins / Docker / Tests]
```

| Layer | Purpose | Universal format | Cursor format |
|---|---|---|---|
| **Skills** | Teach AI how to generate or modify pipeline code | `skills/universal/SKILL-*.md` | `skills/cursor/SKILL-*.md` + `.cursor/skills/` stubs |
| **Commands** | Run operations from terminal or IDE task runner | `pipeline.sh` + `scripts/` + `docs/COMMANDS.md` | Same CLI; Cursor agent calls `./pipeline.sh` |
| **Playbooks** | Orchestrate skills + commands for a full scenario | `playbooks/universal/*.md` | `playbooks/cursor/*.md` with Task subagent steps |

### Commands — dual entry point (bash CLI + optional Makefile)

**Primary (recommended for most developers):** `pipeline.sh` — plain bash, self-documenting, easy to read and modify.

```bash
./pipeline.sh setup              # First-time Jenkins + sample project setup
./pipeline.sh validate           # Validate pipeline.config.yml and .env
./pipeline.sh jenkins up         # Start Jenkins via Docker
./pipeline.sh jenkins down       # Stop Jenkins
./pipeline.sh sample run         # Start sample project locally
./pipeline.sh test unit          # Run unit tests
./pipeline.sh test e2e           # Run Playwright E2E
./pipeline.sh pipeline dry-run   # Validate Jenkinsfile syntax
./pipeline.sh help               # List all commands
```

**Optional (power users):** `Makefile` — thin shortcuts that delegate to `pipeline.sh` internally. No duplicate logic.

```bash
make setup          # → ./pipeline.sh setup
make test-e2e       # → ./pipeline.sh test e2e
make help           # → ./pipeline.sh help
```

```mermaid
flowchart LR
  Dev[Developer] --> CLI[pipeline.sh\nprimary - readable bash]
  Dev --> Make[Makefile\noptional shortcuts]
  Make --> CLI
  CLI --> Scripts[scripts/*.sh]
  Scripts --> Infra[Jenkins / Docker / Tests]
```

IDE integrations (all call the same underlying scripts):
- **Any terminal** — `./pipeline.sh <command>` (primary)
- **Power users** — `make <target>` (optional shortcut)
- **VS Code** — `.vscode/tasks.json` calls `pipeline.sh`
- **Cursor** — agent runs `./pipeline.sh` via Shell tool
- **Claude Code / Copilot** — reference `docs/COMMANDS.md`

### Playbooks — yes, we need them

Playbooks fill the gap between atomic skills and individual commands. They answer: *"I want to onboard a new project — what do I do end-to-end?"*

Each playbook follows a standard structure:
1. **Prerequisites** — what must exist before starting
2. **Questions to answer** — links to `SKILL-setup-questions.md`
3. **Steps** — numbered sequence mixing AI steps and `./pipeline.sh` commands
4. **Verification** — how to confirm success
5. **Troubleshooting** — common failures and fixes

Playbook catalogue:

| Playbook | Scenario |
|---|---|
| `01-first-time-setup` | Clone repo, configure `.env`, start Jenkins, run sample |
| `02-onboard-new-project` | Apply framework to an existing org project |
| `03-add-pipeline-stage` | Add or enable a new stage module |
| `04-migrate-gh-actions-to-jenkins` | Convert `.github/workflows/*.yml` to Jenkins stages |
| `05-migrate-jenkins-to-gh-actions` | Export Jenkins stages to GitHub Actions |
| `06-run-sample-e2e` | Run Playwright tests against sample Angular UI |
| `07-troubleshoot-pipeline` | Diagnose failed stages, logs, config issues |

Universal playbooks are human-readable checklists any developer can follow manually or paste into any AI chat. Cursor playbooks add explicit `Task` subagent spawn points and `AskQuestion` blocks at decision steps.

## Dual-skills strategy: Cursor + Universal

Every skill exists in two forms so the framework works with any AI toolchain:

```mermaid
flowchart LR
  SKILL[Skill topic\ne.g. add-stage]

  subgraph universal [skills/universal/]
    U[Plain markdown\nAI instruction doc\nworks with any LLM]
  end

  subgraph cursor_skills [skills/cursor/]
    C[Cursor-optimised\nTask tool + subagents\nAskQuestion hooks]
  end

  SKILL --> U
  SKILL --> C

  U -->|VS Code + Copilot| IDE1[VS Code]
  U -->|Claude Code CLI| IDE2[Claude Code]
  U -->|ChatGPT / other| IDE3[Any AI assistant]
  C -->|Cursor Agent mode| IDE4[Cursor IDE]
```

### Universal skill format
Each `skills/universal/SKILL-*.md` starts with:
```markdown
## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference it with @file / #file
```

### Cursor skill format
Each `skills/cursor/SKILL-*.md` extends the universal skill with:
- `Task` tool calls to spawn a focused subagent per stage
- `AskQuestion` tool to collect project-specific answers before generating
- `CreatePlan` to store the generated stage plan before writing files

Per-stage subagent strategy (Cursor):

```mermaid
flowchart LR
  Parent[Parent Agent\norchestrator] -->|reads pipeline.config.yml| Router
  Router -->|"reads skills/cursor/SKILL-add-stage.md"| Router
  Router -->|stage=build| SA1[Subagent: build.groovy]
  Router -->|stage=security| SA2[Subagent: security.groovy]
  Router -->|stage=e2e| SA3[Subagent: e2e.groovy]
  SA1 -->|writes| F1[pipeline/stages/01-build.groovy]
  SA2 -->|writes| F2[pipeline/stages/04-security-scan.groovy]
  SA3 -->|writes| F3[pipeline/stages/09-e2e-tests.groovy]
```

## Sample project pipeline flow

### Active profile (`imported-project`)

```mermaid
flowchart TD
  PREP[Prepare workspace] --> CFG[Load Configuration]
  CFG --> BUILD[Build\nDockerfile RUN test gate]
  BUILD --> UT[Unit Tests\ndocker run in image]
  UT --> CQ[Code Quality\nSemgrep]
  CQ --> DEV[Deploy Dev\ndocker compose]
```

### Full production profile

```mermaid
flowchart TD
  PR[PR opened] --> CO[Checkout]
  CO --> BUILD[Build Docker images\n+ Dockerfile test RUN]
  BUILD --> UT[Unit Tests\ndocker run or host-side]
  UT --> CQ[Code Quality\nSemgrep + SonarQube]
  CQ --> SS[Security Scan\nTrivy + OWASP Dep-Check]
  SS --> PKG[Package & Push\nDocker registry]
  PKG --> DEV[Deploy Dev\ndocker compose up]
  DEV --> IT[Integration Tests\nAPI smoke]
  IT --> STG[Deploy Staging]
  STG --> E2E[E2E Tests\nPlaywright]
  E2E --> DAST[DAST - optional\nOWASP ZAP]
  DAST --> PROD[Deploy Prod\nrolling / blue-green]
  PROD --> SMK[Smoke Tests]
  SMK --> NOTIFY[Notify Slack]
```

## Key files to build (in order)

- `config/.env.example` and `pipeline.config.yml`
- `jenkins/Dockerfile`, `docker-compose.yml`, `casc/jenkins.yml`
- `pipeline/Jenkinsfile` (orchestrator that reads config and loads stage files)
- All 14 stage Groovy files under `pipeline/stages/`
- `pipeline.sh` (primary CLI) + `Makefile` (optional shortcuts) + `scripts/` helpers
- `.vscode/tasks.json` (VS Code integration)
- `.cursor/skills/` stubs pointing to `skills/cursor/`
- All 7 `playbooks/universal/*.md` + 7 `playbooks/cursor/*.md`
- `playbooks/README.md` and `docs/PLAYBOOKS.md`
- All 7 `skills/universal/SKILL-*.md` files (plain markdown, any AI assistant)
- All 7 `skills/cursor/SKILL-*.md` files (Cursor Task tool + subagent hooks)
- `skills/README.md` explaining which to use and how
- Sample project: `api-users`, `api-products`, `ui`, Playwright tests
- `pipeline.sh setup` replaces standalone setup — one command: copy `.env`, docker compose up, seed Jenkins job
- Docs: `README.md`, `STARTUP-GUIDE.md`, `STAGES.md`, `COMMANDS.md`, `SUBAGENT-GUIDE.md`
