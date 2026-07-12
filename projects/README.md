# Projects

Onboarded applications live under `projects/<name>/`. The CI/CD framework (Jenkins, pipeline stages, config) stays at the repo root.

## Add a new project

```bash
# Option A — start from scaffold
cp -r projects/_template projects/my-app

# Option B — copy your existing app
mkdir -p projects/my-app
cp -r /path/to/your/app/* projects/my-app/

# Wire config, validate, seed Jenkins, and run first build
./pipeline.sh onboard my-app --seed --build
```

Each onboarded project owns **`projects/<name>/pipeline.config.yml`** — stage toggles, services, and test settings. Jenkins jobs resolve this file automatically from the job name (`JOB_NAME`). You no longer need to edit the global `config/pipeline.config.yml` when adding a project.

## Unit tests — language-agnostic (Dockerfile RUN)

**Default pattern:** unit tests run **during `docker build`**, not in a separate Jenkins stage.

Each service `Dockerfile` includes a `RUN` step with your test command. If tests fail, the `RUN` exits non-zero, **`docker build` fails immediately**, and the pipeline stops — no hang loops, no extra test image, no compose test service.

```dockerfile
# Example — Python (pytest)
RUN echo "=== [unit-test] START ===" && \
    python -m pytest tests/ -v --tb=short && \
    echo "=== [unit-test] PASSED ==="

# Example — Go
# RUN echo "=== [unit-test] START ===" && go test ./... && echo "=== [unit-test] PASSED ==="

# Example — Node
# RUN echo "=== [unit-test] START ===" && npm test && echo "=== [unit-test] PASSED ==="

# Example — Java
# RUN echo "=== [unit-test] START ===" && mvn -B test && echo "=== [unit-test] PASSED ==="
```

Config (`projects/<name>/pipeline.config.yml`):

```yaml
project:
  tests:
    enabled: true          # master switch — false for projects with no tests

stages:
  build:
    enabled: true
    run_tests_in_dockerfile: true    # false when Dockerfile has no test RUN step
    services: [api]
  unit_tests:
    enabled: true                    # false to skip container test stage only
```

### Disable tests (projects without a test suite)

| Goal | Config |
|------|--------|
| **No tests at all** | `project.tests.enabled: false` + remove test `RUN` from Dockerfiles |
| **Build only, no test stage** | `stages.unit_tests.enabled: false` (keep Dockerfile `RUN` gate if desired) |
| **Test stage only, no Dockerfile gate** | `stages.build.run_tests_in_dockerfile: false` + `stages.unit_tests.enabled: true` |

Example: [config/pipeline.config.no-tests.example.yml](../config/pipeline.config.no-tests.example.yml)

Day-one profile **without tests**: enable `build` + `deploy_dev`; set `project.tests.enabled: false`.

The build stage logs `[build] START`, `[build] SUCCESS`, or `[build] FAILED` per service; Dockerfile `RUN` test output streams to the Jenkins console.

**`.dockerignore`:** must not exclude `tests/` or test dependency files (e.g. `requirements-dev.txt`) needed by the test `RUN` step.

## Required folder structure

Each project is a self-contained application tree. One subdirectory per **build service** listed in `stages.build.services`.

### Minimum (single API — day-one profile)

```
projects/my-app/
├── docker-compose.yml       # per-project deploy (see below)
└── api/                     # service name must match stages.build.services
    ├── Dockerfile           # required — build + unit tests (RUN step)
    ├── requirements.txt     # app dependencies
    ├── requirements-dev.txt # test dependencies (pytest, etc.)
    ├── app.py               # your application code
    └── tests/               # test sources (executed in Dockerfile RUN)
        └── test_*.py
```

Start from `projects/_template/` — it matches this layout.

### Multi-service example

```
projects/billing/
├── docker-compose.yml
├── api-users/
│   ├── Dockerfile           # each Dockerfile runs its own tests in RUN
│   ├── requirements.txt
│   └── tests/
├── api-products/
│   ├── Dockerfile
│   ├── requirements.txt
│   └── tests/
└── ui/                      # optional frontend
    ├── Dockerfile
    ├── package.json
    └── e2e/                 # if e2e_tests stage is enabled
```

Configure services in `config/pipeline.config.yml`:

```yaml
stages:
  build:
    services:
      - api-users
      - api-products
      - ui
```

The build stage runs `docker build ./<service>/` for each entry.

## What is required (by stage)

| Stage | Required in `projects/<name>/` |
|-------|--------------------------------|
| **build** | `<service>/Dockerfile` with test `RUN` step (gates image build) |
| **unit_tests** | Runs test command in built container (`stages.unit_tests.docker_command` or auto-detect) |
| **deploy_dev** | `docker-compose.yml` at project root when `deploy_dev.method: docker-compose` |
| **deploy_staging / deploy_prod** | Same project `docker-compose.yml` (with compose project name isolation in stage) |
| **e2e_tests** | `ui/e2e/` with Playwright config (if enabled) |
| **integration** | Running app reachable after deploy (no extra files required) |

### Day-one recommended profile

Enable the minimum for a fast first build:

| Stage | Enabled | Notes |
|-------|---------|-------|
| build | yes | Docker build; Dockerfile `RUN` gates on tests |
| unit_tests | yes | Re-runs tests in built container (visible Jenkins stage + logs) |
| deploy_dev | yes | uses project `docker-compose.yml` |
| checkout | no | local Jenkins demo skips SCM |
| code_quality, security_scan, package | no | enable when ready |
| deploy_prod | no | enable with approval when ready |

## Is `docker-compose.yml` per project?

**Yes.** Each onboarded project has its own `docker-compose.yml` at `projects/<name>/docker-compose.yml`.

This is **separate** from `jenkins/docker-compose.yml`, which runs the CI infrastructure (Jenkins controller, optional agent, SonarQube).

| File | Purpose |
|------|---------|
| `jenkins/docker-compose.yml` | CI platform — Jenkins, agents, tooling |
| `projects/<name>/docker-compose.yml` | **Your application** — dev/staging/prod deploy for that project |

When `deploy_dev`, `deploy_staging`, or `deploy_prod` is enabled with `method: docker-compose`, the pipeline runs compose **inside** `projects/<name>/`:

```bash
docker compose -f docker-compose.yml up -d --build   # from project root
```

Each project's compose file defines only its own services (API, UI, databases, etc.). Projects do not share a compose file.

Example from the template:

```yaml
# projects/my-app/docker-compose.yml
services:
  api:
    build: ./api
    ports:
      - "${API_PORT:-8090}:8000"
    healthcheck:
      test: ["CMD", "python3", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"]
```

## Configuration

Each onboarded project has its own profile at **`projects/<name>/pipeline.config.yml`**:

```yaml
# projects/my-app/pipeline.config.yml
project:
  name: my-app
  root: projects/my-app
  language: python

stages:
  build:
    enabled: true
    services: [api]
  deploy_dev:
    enabled: true
    method: docker-compose
```

Created automatically by `./pipeline.sh onboard my-app`. Jenkins resolves this file from the job name — no global config edit required.

```bash
# config/.env (local CLI default — updated by onboard)
PROJECT_NAME=my-app
PROJECT_ROOT=projects/my-app
```

Repo-root demos (`demo-project`, `sample-project`) use the global fallback `config/pipeline.config.yml`.

## Checklist before onboarding

```
- [ ] Code lives under projects/<name>/ (not repo root)
- [ ] One subfolder per service in stages.build.services
- [ ] Each service Dockerfile has a test RUN step (language-agnostic)
- [ ] docker-compose.yml at project root if deploy_dev uses docker-compose
- [ ] projects/<name>/pipeline.config.yml with stage toggles + build.services
- [ ] unit_tests disabled unless using legacy host-side runner
- [ ] config/.env: PROJECT_NAME + PROJECT_ROOT
- [ ] ./pipeline.sh validate passes
```

## AI-assisted onboarding

In Cursor Agent mode:

```
/onboard-project
```

Or:

```
Onboard my project in projects/my-app/ using @.cursor/skills/onboard-project/SKILL.md
```

See [playbooks/cursor/02-onboard-new-project.md](../playbooks/cursor/02-onboard-new-project.md).

## Commands

| Command | Purpose |
|---------|---------|
| `./pipeline.sh onboard <name>` | Point config at `projects/<name>/` and validate |
| `./pipeline.sh onboard <name> --seed` | Also create Jenkins job |
| `./pipeline.sh onboard <name> --build` | Seed + trigger first build |
| `./pipeline.sh jenkins build <name>` | Re-run pipeline |
