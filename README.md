# Enterprise CI/CD Pipeline Framework

A modular, production-ready Jenkins CI/CD pipeline framework with pluggable stages, externalized configuration, and AI-assisted setup via skills and playbooks.

Works with **any IDE** (VS Code, Cursor, Claude Code) and any terminal.

## Quick Start

```bash
# 1. Clone and enter the repo
cd ci-pipeline

# 2. First-time setup (creates config/.env, starts Jenkins, seeds demo job)
./pipeline.sh setup

# 3. Run the onboarded project pipeline (build → test → code quality → deploy)
./pipeline.sh jenkins build imported-project

# 4. Open Jenkins and view the pipeline
open http://localhost:8080/job/imported-project/

# 5. Re-run the pipeline anytime
./pipeline.sh jenkins build imported-project
```

## Architecture

Config and CLI drive a modular Jenkins pipeline. Your app lives under `projects/<name>/`; stages are toggled in YAML and loaded dynamically from Groovy modules.

```mermaid
flowchart TB
  subgraph config [Configuration]
    ENV[config/.env]
    PC[config/pipeline.config.yml]
  end

  subgraph cli [CLI Layer]
    PS[pipeline.sh]
    MK[Makefile optional]
  end

  subgraph jenkins [Jenkins]
    JK[Controller]
    JA[Agent + Docker socket]
  end

  subgraph pipeline [Pipeline]
    JF[Jenkinsfile orchestrator]
    ST[pipeline/stages/*.groovy]
  end

  subgraph apps [Applications]
    PROJ[projects/name]
  end

  ENV --> JK
  PC --> JF
  PS --> JK
  MK --> PS
  JK --> JA --> JF --> ST --> PROJ
```

**Deep dive:** [Architecture Overview](docs/ARCHITECTURE.md) — configuration flow, execution paths, onboarding, and extension points.

## Repository Layout

| Path | Purpose |
|------|---------|
| `config/` | Externalized `.env` and `pipeline.config.yml` stage toggles |
| `jenkins/` | Docker setup, JCasC, compose files |
| `pipeline/` | Jenkinsfile + modular stage Groovy files |
| `projects/` | Onboarded applications (`projects/<name>/`, scaffold in `_template/`) |
| `pipeline.sh` | Primary CLI (readable bash) |
| `Makefile` | Optional shortcuts delegating to `pipeline.sh` |
| `skills/` | AI instruction docs (universal + Cursor) |
| `playbooks/` | End-to-end workflows (universal + Cursor) |
| `docs/` | Detailed guides (architecture, stages, commands) |

## Stage Toggles

Enable, disable, or remove stages per project in `config/pipeline.config.yml`:

```yaml
project:
  name: imported-project
  root: projects/imported-project
  tests:
    enabled: true   # false for projects with no unit tests

stages:
  checkout:       { enabled: false }
  build:          { enabled: true, run_tests_in_dockerfile: true }
  unit_tests:     { enabled: true }
  code_quality:   { enabled: true, sonarqube: { enabled: false } }
  security_scan:  { enabled: false }
  deploy_dev:     { enabled: true }
  deploy_prod:    { enabled: false, require_approval: true }
```

See [config/pipeline.config.yml](config/pipeline.config.yml) for the live profile and [config/pipeline.config.no-tests.example.yml](config/pipeline.config.no-tests.example.yml) to disable tests.

## Active project: `imported-project`

The default `pipeline.config.yml` points at a real onboarded Flask app under `projects/imported-project/`.

| Stage | Enabled | What it does |
|-------|---------|--------------|
| **build** | yes | `docker build ./web/` — Dockerfile `RUN` gates on unit tests |
| **unit_tests** | yes | `docker run` pytest in built image (visible Jenkins stage) |
| **code_quality** | yes | Semgrep `p/default` on project source |
| **deploy_dev** | yes | `docker compose up` — app at http://localhost:5000 |

```bash
./pipeline.sh onboard imported-project --seed
./pipeline.sh jenkins build imported-project
```

Job URL: http://localhost:8080/job/imported-project/

## Unit tests (language-agnostic)

Two layers (both configurable):

1. **Build gate** — `RUN <test-command>` in each service `Dockerfile`; `docker build` fails fast on non-zero exit.
2. **Unit Tests stage** — re-runs tests in the built container (`stages.unit_tests.docker_command` or auto-detect).

**Disable tests** when a project has no suite:

| Setting | Effect |
|---------|--------|
| `project.tests.enabled: false` | Master off — skips Unit Tests stage; no Dockerfile test `RUN` expected |
| `stages.unit_tests.enabled: false` | Skips Unit Tests stage only |
| `stages.build.run_tests_in_dockerfile: false` | Build images only — omit test `RUN` from Dockerfiles |

## Code quality

Enable `stages.code_quality` in `pipeline.config.yml`. Default tool: **Semgrep** (`p/default`). SonarQube runs only when `stages.code_quality.sonarqube.enabled: true` and credentials are configured.

```yaml
code_quality:
  enabled: true
  tools: [semgrep]
  sonarqube:
    enabled: false
```

## CLI Commands

```bash
./pipeline.sh setup              # First-time setup (Jenkins + demo job)
./pipeline.sh demo               # Jenkins pipeline demo (recommended)
./pipeline.sh jenkins build      # Re-run build → test → deploy in Jenkins
./pipeline.sh validate           # Validate config and pipeline structure
./pipeline.sh onboard <name>     # Wire projects/<name>/ into pipeline config
./pipeline.sh jenkins up         # Start Jenkins (Docker/Podman)
./pipeline.sh jenkins down       # Stop Jenkins
./pipeline.sh demo stop          # Stop deployed demo app
./pipeline.sh pipeline run       # Local pipeline without Jenkins
./pipeline.sh help               # Full command list
```

Optional: `make setup`, `make test-e2e`, etc.

## IDE Support

| IDE / Tool | How to use |
|------------|------------|
| **Any terminal** | `./pipeline.sh <command>` |
| **VS Code** | Command Palette → Tasks (`.vscode/tasks.json`) |
| **Cursor** | Agent mode + `skills/cursor/` + `playbooks/cursor/` |
| **Copilot / Claude Code** | Paste `skills/universal/` into chat |
| **Power users** | `make <target>` shortcuts |

## Add your project

Applications live under `projects/<name>/` — one folder per onboarded app, not at the repo root.

```bash
cp -r projects/_template projects/my-app
./pipeline.sh onboard my-app --seed --build
```

**Minimum structure:**

```
projects/my-app/
├── docker-compose.yml       # per-project app deploy (not jenkins/docker-compose.yml)
└── api/
    ├── Dockerfile           # build + unit tests (RUN step inside)
    ├── requirements.txt
    ├── requirements-dev.txt
    └── tests/
```

Each name in `stages.build.services` (e.g. `api`) must be a subfolder with its own `Dockerfile` that includes a **test `RUN` step** (language-agnostic). The project's `docker-compose.yml` defines how **that app** runs in dev/staging/prod; Jenkins itself uses `jenkins/docker-compose.yml`.

Full requirements, multi-service layout, and stage-by-stage checklist: **[projects/README.md](projects/README.md)**.

## Demo & onboarded projects

| Profile | Location | Pipeline stages (typical) |
|---------|----------|---------------------------|
| **imported-project** (active) | `projects/imported-project/` | build, unit_tests, code_quality, deploy_dev |
| **Template scaffold** | `projects/_template/` | Copy to start a new app |
| **No tests** | `config/pipeline.config.no-tests.example.yml` | build + deploy_dev only |
| **Full stack** | `config/pipeline.config.full.yml` | All stages — polyglot sample |

Onboard a new app: `cp -r projects/_template projects/my-app` then `./pipeline.sh onboard my-app --seed --build`.

## Documentation

- [Projects guide](projects/README.md) — required structure, docker-compose per project, onboarding checklist
- [Architecture Overview](docs/ARCHITECTURE.md) — system map, config flow, execution paths
- [Startup Guide](docs/STARTUP-GUIDE.md) — step-by-step getting started
- [Stages Reference](docs/STAGES.md) — every pipeline stage explained
- [Commands Reference](docs/COMMANDS.md) — all CLI commands
- [Playbooks Index](docs/PLAYBOOKS.md) — end-to-end workflows
- [Subagent Guide](docs/SUBAGENT-GUIDE.md) — Cursor subagent orchestration
- [Skills README](skills/README.md) — AI-assisted pipeline generation
- [Playbooks README](playbooks/README.md) — workflow catalogue

## Open Source Tools

Semgrep, SonarQube Community, OWASP Dependency-Check, Trivy, OWASP ZAP, Playwright, pytest, Jenkins

## License

Use and adapt freely within your organisation.
