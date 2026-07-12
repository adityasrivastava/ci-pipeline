# Architecture Overview

This document explains how the Enterprise CI/CD Pipeline framework fits together — configuration, execution paths, Jenkins integration, and where your application code lives. Read this first if you want a mental model before diving into [STARTUP-GUIDE.md](STARTUP-GUIDE.md) or [STAGES.md](STAGES.md).

## Design principlesf


| Principle               | What it means                                                                   |
| ----------------------- | ------------------------------------------------------------------------------- |
| **Config-driven**       | Enable or disable stages in `config/pipeline.config.yml` without editing Groovy |
| **Modular stages**      | Each pipeline step is a file in `pipeline/stages/` loaded on demand             |
| **Single orchestrator** | `pipeline/Jenkinsfile` wires stages; it does not contain stage logic            |
| **Dual execution**      | Same stages run in Jenkins or locally via `./pipeline.sh pipeline run`          |
| **Project isolation**   | Applications live under `projects/<name>/`; the framework stays in repo root    |




## High-level system map

```mermaid
flowchart TB
  subgraph user [You]
    DEV[Developer / IDE]
    TERM[Terminal CLI]
  end

  subgraph config [Configuration layer]
    ENV["config/.env<br/>secrets, ports, registry"]
    PC["config/pipeline.config.yml<br/>project + stage toggles"]
  end

  subgraph cli [CLI layer]
    PS[pipeline.sh]
    SCRIPTS[scripts/*.sh]
  end

  subgraph infra [Infrastructure]
    JK[Jenkins controller]
    JA[Jenkins agent]
    DK[Docker / Podman]
  end

  subgraph pipeline [Pipeline layer]
    JF[Jenkinsfile orchestrator]
    SH[pipeline/lib/stage-helpers.groovy]
    ST["pipeline/stages/*.groovy<br/>00–13 modular stages"]
  end

  subgraph apps [Application layer]
    PROJ["projects/<name>/<br/>Dockerfile, compose, tests"]
  end

  DEV --> TERM --> PS --> SCRIPTS
  PS --> JK
  ENV --> JK
  ENV --> SCRIPTS
  PC --> JF
  PC --> SCRIPTS
  JK --> JA
  JA --> JF
  JF --> SH
  JF --> ST
  ST --> DK
  ST --> PROJ
  SCRIPTS --> DK
  SCRIPTS --> PROJ
```





## Repository layout

```
ci-pipeline/
├── config/
│   ├── .env                    # Secrets and runtime settings (not committed)
│   ├── .env.example            # Template for first-time setup
│   ├── pipeline.config.yml     # Active profile (stage toggles + project pointer)
│   └── pipeline.config.full.yml # Full polyglot profile (reference)
├── jenkins/
│   ├── docker-compose.yml      # Local Jenkins controller (+ optional agent, SonarQube)
│   └── casc/jenkins.yml        # Jenkins Configuration as Code
├── pipeline/
│   ├── Jenkinsfile             # SCM-based orchestrator (production)
│   ├── Jenkinsfile.local       # Inline script for local demo (no Git)
│   ├── lib/stage-helpers.groovy
│   └── stages/                 # One Groovy module per stage (00–13)
├── projects/
│   ├── _template/              # Scaffold for new apps
│   └── <name>/                 # Your onboarded application
├── scripts/                    # Bash implementation behind pipeline.sh
├── skills/                     # AI instruction docs (universal + Cursor)
├── playbooks/                  # End-to-end workflows
└── pipeline.sh                 # Primary CLI entry point
```



## Configuration flow

Two files drive almost all behaviour. They are read at different points in the lifecycle.

```mermaid
flowchart LR
  subgraph env [config/.env]
    E1[JENKINS_ADMIN_PASSWORD]
    E2[DOCKER_REGISTRY]
    E3[PROJECT_NAME / PROJECT_ROOT]
    E4[SONAR_TOKEN, SLACK_WEBHOOK_URL]
  end

  subgraph yml [Pipeline config]
    Y1["projects/<name>/pipeline.config.yml"]
    Y2["config/pipeline.config.yml (fallback)"]
  end

  subgraph consumers [Who reads it]
    C1[pipeline.sh / scripts]
    C2[Jenkins controller env]
    C3[Jenkinsfile Load Configuration]
    C4[Individual stage modules]
  end

  env --> C1
  env --> C2
  yml --> C3
  yml --> C4
  C3 -->|sets PROJECT_ROOT_DIR, PROJECT_SERVICES| C4
```





### `config/.env` — runtime and secrets

Used by `pipeline.sh`, Docker Compose, and Jenkins environment injection. Typical keys:

- **Jenkins:** `JENKINS_PORT`, `JENKINS_ADMIN_PASSWORD`, `JENKINS_MODE`
- **Project:** `PROJECT_NAME`, `PROJECT_ROOT` (e.g. `projects/my-app`)
- **Registry:** `DOCKER_REGISTRY`, `DOCKER_REGISTRY_TOKEN`
- **Integrations:** `SONAR_TOKEN`, `SLACK_WEBHOOK_URL`



### `projects/<name>/pipeline.config.yml` — per-project profile

Each onboarded app owns its stage toggles and build settings. Jenkins resolves the config from **`JOB_NAME`**:

1. `projects/<job-name>/pipeline.config.yml` if it exists
2. else `config/pipeline.config.yml` (fallback for repo-root demos)

Defines:

- **Which app** — `project.root: projects/my-app`
- **Which stages run** — `stages.<key>.enabled: true|false`
- **Stage options** — e.g. `stages.build.services: [api]`, `stages.deploy_dev.environment: dev`

### `config/pipeline.config.yml` — global fallback

Used only when no per-project config exists (e.g. `demo-project`, `sample-project` at repo root).

When a stage is disabled, the Jenkinsfile `when { expression { isStageEnabled('...') } }` block skips it entirely — no code change required.

## Pipeline execution flow



### Jenkins path (primary)

This is the path `./pipeline.sh demo` and `./pipeline.sh jenkins build` use.

```mermaid
sequenceDiagram
  participant CLI as pipeline.sh
  participant JK as Jenkins
  participant JF as Jenkinsfile
  participant CFG as pipeline.config.yml
  participant ST as stages/*.groovy
  participant DK as Docker
  participant APP as projects/my-app

  CLI->>JK: Trigger build (seeded job)
  JK->>JF: Execute pipeline
  JF->>CFG: Load Configuration (readYaml)
  JF->>JF: applyProjectConfig() → PROJECT_ROOT_DIR
  JF->>JF: detectContainerRuntime() → CONTAINER_CMD
  loop Each enabled stage
    JF->>JF: isStageEnabled(key)?
    JF->>ST: loadStage('NN-name').call()
    ST->>APP: build / test / deploy in project dir
    ST->>DK: docker build, compose up, scan images
  end
  JF->>ST: post { notify } if enabled
```



**Key mechanics in** `pipeline/Jenkinsfile`**:**

1. **Load Configuration** — reads YAML, sets `PROJECT_ROOT_DIR` and `PROJECT_SERVICES`
2. **Stage gating** — `isStageEnabled()` checks `stages.<key>.enabled`
3. **Dynamic loading** — `loadStage('01-build')` reads and evaluates `pipeline/stages/01-build.groovy`
4. **Post block** — `notify` runs in `post { always }` rather than as a regular stage



### Local path (no Jenkins)

`./pipeline.sh pipeline run` mirrors the enabled stages using bash in `scripts/run-pipeline.sh`. Useful for quick iteration without waiting for Jenkins.

```mermaid
flowchart LR
  A[pipeline.sh pipeline run] --> B[scripts/run-pipeline.sh]
  B --> C[Read config/.env]
  B --> D[Build Docker image]
  B --> E[pytest unit tests]
  B --> F[docker compose deploy]
  D --> E --> F
```



Local run uses `PROJECT_ROOT` from `.env` directly. It does not re-read every stage toggle from YAML today — use `./pipeline.sh pipeline dry-run` to validate the full Jenkins path.

## Stage pipeline flow

Stages run in fixed order. Each is independently toggleable.

```mermaid
flowchart TB
  LC[Load Configuration] --> CO{checkout?}
  CO -->|yes| S00[00 Checkout]
  CO -->|skip| BU
  S00 --> BU{build?}
  BU -->|yes| S01[01 Build]
  BU -->|skip| UT
  S01 --> UT{unit_tests?}
  UT -->|yes| S02[02 Unit Tests]
  UT -->|skip| CQ
  S02 --> CQ{code_quality?}
  CQ --> S03[03 Code Quality]
  S03 --> SS{security_scan?}
  SS --> S04[04 Security Scan]
  S04 --> PK{package?}
  PK --> S05[05 Package & Push]
  S05 --> DD{deploy_dev?}
  DD --> S06[06 Deploy Dev]
  S06 --> IT{integration?}
  IT --> S07[07 Integration Tests]
  S07 --> DS{deploy_staging?}
  DS --> S08[08 Deploy Staging]
  S08 --> E2E{e2e_tests?}
  E2E --> S09[09 E2E Playwright]
  S09 --> DA{dast?}
  DA --> S10[10 DAST]
  S10 --> DP{deploy_prod?}
  DP --> S11[11 Deploy Prod]
  S11 --> SM{smoke_tests?}
  SM --> S12[12 Smoke Tests]
  S12 --> NT
  S12 --> NT{notify?}
  NT -->|post always| S13[13 Notify]

  style LC fill:#e8f4fc
  style S13 fill:#f0f0f0
```



See [STAGES.md](STAGES.md) for tool details, defaults, and profile recommendations.

### Inside a stage module

Every stage file in `pipeline/stages/` returns a closure. Example pattern from build:

```groovy
return {
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR}"
    def services = env.PROJECT_SERVICES.split(',')
    // ... run docker build, tests, deploy, etc.
}
```

Shared helpers live in `pipeline/lib/stage-helpers.groovy` (`getProjectDir()`, `getServices()`, etc.).

### Unit tests during build (language-agnostic)

By default (`stages.build.run_tests_in_dockerfile: true`), each service `Dockerfile` runs unit tests in a `RUN` step before the image is tagged. The build stage (`01-build.groovy`):

1. Runs `docker build` per service (test output from Dockerfile `RUN` echoes)
2. Logs `[build] START` / `[build] SUCCESS` / `[build] FAILED` per service
3. Calls `error()` immediately if `docker build` exits non-zero (failed test or build step)

The separate `unit_tests` stage is **disabled by default** and exists only for legacy host-side pytest/Jest.

## Project onboarding flow

Applications are onboarded under `projects/<name>/`, not at the repo root.

```mermaid
flowchart TB
  A[Copy _template or existing app] --> B["projects/my-app/"]
  B --> C["./pipeline.sh onboard my-app"]
  C --> D[Create projects/my-app/pipeline.config.yml]
  C --> E[Update config/.env PROJECT_ROOT]
  C --> F[./pipeline.sh validate]
  F --> G{--seed?}
  G -->|yes| H[scripts/seed-local-demo-job.sh]
  G -->|no| I[Done]
  H --> J{--build?}
  J -->|yes| K[Trigger Jenkins build]
  J -->|no| I
  K --> I
```



After onboarding, Jenkins builds target `projects/my-app/` based on `project.root` in the YAML config.

### Required project structure

Each onboarded app is self-contained under `projects/<name>/`:

```
projects/my-app/
├── docker-compose.yml       # this project's deploy (not jenkins/docker-compose.yml)
└── api/                     # one folder per stages.build.services entry
    ├── Dockerfile           # includes test RUN step
    ├── requirements.txt
    └── tests/
```

| Requirement | Details |
|-------------|---------|
| Location | `projects/<name>/` — never at repo root |
| Build services | Subfolder + `Dockerfile` per name in `stages.build.services` |
| Unit tests | **Default:** test `RUN` in each `Dockerfile` (language-agnostic). **Legacy:** `<service>/tests/` (pytest) or `ui/package.json` (Jest) with `unit_tests` stage enabled |
| Deploy | Project-root `docker-compose.yml` when deploy stages use `method: docker-compose` |

### docker-compose: two different files

| File | Scope |
|------|-------|
| `jenkins/docker-compose.yml` | CI infrastructure — Jenkins controller, agent, SonarQube |
| `projects/<name>/docker-compose.yml` | **Individual project** — that app's services for dev/staging/prod |

Deploy stages (`deploy_dev`, `deploy_staging`, `deploy_prod`) run compose from the project directory (`project.root`). Each project owns its compose file; projects do not share one.

See [projects/README.md](../projects/README.md) for multi-service layouts and the full stage checklist.

## Jenkins infrastructure

Local development runs Jenkins in Docker with the repo mounted read-only.

```mermaid
flowchart TB
  subgraph host [Host machine]
    SOCK["/var/run/docker.sock"]
    REPO["repo → /workspace/ci-pipeline"]
  end

  subgraph compose [jenkins/docker-compose.yml]
    JK[Jenkins controller :8080]
    JA[Jenkins agent profile: agent]
    SQ[SonarQube profile: full]
  end

  SOCK --> JK
  SOCK --> JA
  REPO --> JK
  REPO --> JA
  JK <-->|agent protocol| JA
```




| Component              | Purpose                                                                        |
| ---------------------- | ------------------------------------------------------------------------------ |
| **Jenkins controller** | UI, job scheduling, runs pipeline when agent unavailable                       |
| **Jenkins agent**      | Optional; mounts Docker socket for image builds                                |
| **Volume mounts**      | Repo at `/workspace/ci-pipeline`; config at `/config`; pipeline at `/pipeline` |
| **SonarQube**          | Optional profile for code quality stage                                        |


**Local demo job:** `./pipeline.sh jenkins seed` creates a Pipeline job using `Jenkinsfile.local` (inline script, no Git SCM). Production setups use `Jenkinsfile` with SCM checkout.

## CLI command map

`pipeline.sh` is a thin router to `scripts/*.sh`.

```mermaid
flowchart LR
  PS[pipeline.sh]

  PS --> S1[setup-jenkins.sh]
  PS --> S2[validate-config.sh]
  PS --> S3[onboard-project.sh]
  PS --> S4[seed-local-demo-job.sh]
  PS --> S5[trigger-jenkins-build.sh]
  PS --> S6[run-pipeline.sh]
  PS --> S7[teardown.sh / clean-teardown.sh]
  PS --> S8[run-e2e.sh / run-integration.sh]
```




| Command group         | Script                     | Effect                               |
| --------------------- | -------------------------- | ------------------------------------ |
| `setup`, `jenkins up` | `setup-jenkins.sh`         | Copy `.env`, start Jenkins stack     |
| `validate`            | `validate-config.sh`       | Check YAML, env, stage files         |
| `onboard <name>`      | `onboard-project.sh`       | Point config at `projects/<name>/`   |
| `jenkins seed`        | `seed-local-demo-job.sh`   | Create local Pipeline job            |
| `jenkins build`       | `trigger-jenkins-build.sh` | Queue build and wait                 |
| `pipeline run`        | `run-pipeline.sh`          | Local build → test → deploy          |
| `clean`, `teardown`   | `teardown.sh`              | Stop stacks, optional volume removal |


Full command list: [COMMANDS.md](COMMANDS.md).

## AI-assisted layer

Skills and playbooks sit above the CLI — they do not change runtime behaviour.

```mermaid
flowchart TB
  subgraph ai [AI layer]
    SK[skills/universal + skills/cursor]
    PB[playbooks/universal + playbooks/cursor]
    CS[.cursor/skills/]
  end

  subgraph runtime [Runtime]
    PS[pipeline.sh]
    CFG[config/]
    PL[pipeline/]
  end

  SK -->|instructs| PS
  SK -->|edits| CFG
  SK -->|edits| PL
  PB --> SK
  CS --> PB
```



Use playbooks for end-to-end workflows ([PLAYBOOKS.md](PLAYBOOKS.md)). Use skills when you want an AI agent to modify config or add stages.

## Extension points


| Goal                          | Where to change                                                       |
| ----------------------------- | --------------------------------------------------------------------- |
| Enable/disable a stage        | `config/pipeline.config.yml` → `stages.<key>.enabled`                 |
| Point at a different app      | `project.root` in YAML + `PROJECT_ROOT` in `.env`                     |
| Change build/deploy behaviour | Edit `pipeline/stages/NN-*.groovy`                                    |
| Add a new stage               | New file in `pipeline/stages/`, wire in `Jenkinsfile`, add config key |
| New CLI command               | Add script under `scripts/`, route in `pipeline.sh`                   |
| Jenkins plugins / settings    | `jenkins/casc/jenkins.yml`, `jenkins/Dockerfile`                      |


See [playbooks/universal/03-add-pipeline-stage.md](../playbooks/universal/03-add-pipeline-stage.md) for adding stages.

## Typical journeys



### First-time developer

```
clone → cp config/.env.example config/.env → ./pipeline.sh setup
→ open Jenkins → ./pipeline.sh jenkins build → view stages in UI
```



### Onboard a new service

```
cp -r projects/_template projects/my-api
→ ./pipeline.sh onboard my-api --seed --build
→ tune stages in pipeline.config.yml
```



### Fast demo profile

Use the default `pipeline.config.yml` (build, unit_tests, deploy_dev enabled; security and E2E disabled). For the full 14-stage profile, copy `pipeline.config.full.yml` over the active config.

## Related documentation


| Document                                    | Focus                            |
| ------------------------------------------- | -------------------------------- |
| [STARTUP-GUIDE.md](STARTUP-GUIDE.md)        | Step-by-step first run           |
| [STAGES.md](STAGES.md)                      | Stage catalogue and tools        |
| [COMMANDS.md](COMMANDS.md)                  | Full CLI reference               |
| [PLAYBOOKS.md](PLAYBOOKS.md)                | Workflow index                   |
| [projects/README.md](../projects/README.md) | Project folder conventions       |
| [DEMO-PERFORMANCE.md](DEMO-PERFORMANCE.md)  | Timing for demo vs full profiles |


