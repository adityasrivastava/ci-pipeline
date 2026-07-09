# Enterprise CI/CD Pipeline Framework

A modular, production-ready Jenkins CI/CD pipeline framework with pluggable stages, externalized configuration, and AI-assisted setup via skills and playbooks.

Works with **any IDE** (VS Code, Cursor, Claude Code) and any terminal.

## Quick Start

```bash
# 1. Clone and enter the repo
cd ci-pipeline

# 2. First-time setup (creates config/.env, starts Jenkins, seeds demo job)
./pipeline.sh setup

# 3. Run the Jenkins pipeline demo (build → test → deploy)
./pipeline.sh demo

# 4. Open Jenkins and view the pipeline
open http://localhost:8080/job/demo-project/

# 5. Re-run the pipeline anytime
./pipeline.sh jenkins build
```

## Architecture

```mermaid
flowchart TB
  subgraph config [Configuration]
    ENV[config/.env]
    PC[config/pipeline.config.yml]
  end

  subgraph cli [CLI Layer]
    PS[pipeline.sh primary]
    MK[Makefile optional]
  end

  subgraph jenkins [Jenkins]
    JK[Controller Docker or existing]
    JA[Agent]
  end

  subgraph pipeline [Pipeline]
    JF[Jenkinsfile orchestrator]
    ST[pipeline/stages/*.groovy]
  end

  ENV --> JK
  PC --> JF
  PS --> JK
  MK --> PS
  JK --> JA --> JF --> ST
```

## Repository Layout

| Path | Purpose |
|------|---------|
| `config/` | Externalized `.env` and `pipeline.config.yml` stage toggles |
| `jenkins/` | Docker setup, JCasC, compose files |
| `pipeline/` | Jenkinsfile + modular stage Groovy files |
| `projects/` | Onboarded applications (`projects/<name>/`) |
| `pipeline.sh` | Primary CLI (readable bash) |
| `Makefile` | Optional shortcuts delegating to `pipeline.sh` |
| `skills/` | AI instruction docs (universal + Cursor) |
| `playbooks/` | End-to-end workflows (universal + Cursor) |
| `sample-project/` | Hello World: 2 Python APIs + Angular UI |
| `docs/` | Detailed guides |

## Stage Toggles

Enable, disable, or remove stages per project in `config/pipeline.config.yml`:

```yaml
stages:
  checkout:       { enabled: true }
  build:          { enabled: true }
  unit_tests:     { enabled: true }
  integration:    { enabled: false }   # disable for small projects
  dast:           { enabled: false }   # enable for regulated projects
  deploy_prod:    { enabled: true, require_approval: true }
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

## Sample Project

| Service | URL | Tech |
|---------|-----|------|
| UI | http://localhost:4200 | Angular |
| Users API | http://localhost:8001 | Python FastAPI |
| Products API | http://localhost:8002 | Python FastAPI |

## Documentation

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
