# 02 — Onboard a New Project

Wire a new application into the shared Jenkins pipeline under `projects/<name>/`.

## Prerequisites

- Completed [01-first-time-setup](01-first-time-setup.md)
- Jenkins running (`./pipeline.sh jenkins up`)
- Project builds with Docker (or can adapt to stage modules)

## Questions to answer

| Question | Skill |
|----------|-------|
| Project name and layout? | [SKILL-onboard-project.md](../skills/universal/SKILL-onboard-project.md) |
| Which stages apply on day one? | [stage-toggles](../skills/universal/stage-toggles.md) |
| Registry and env vars? | [SKILL-setup-questions.md](../skills/universal/SKILL-setup-questions.md) |
| Config file structure? | [pipeline-config](../skills/universal/pipeline-config.md) |

## Steps

```mermaid
flowchart TD
  A[projects/name folder] --> B[pipeline.config.yml]
  B --> C[config/.env]
  C --> D[validate + dry-run]
  D --> E[Jenkins seed + build]
```

### 1. Add project code

```bash
cp -r projects/_template projects/my-app
# or copy your existing app into projects/my-app/
```

**Required structure** (minimum single-service):

```
projects/my-app/
├── docker-compose.yml       # per-project app deploy
└── api/
    ├── Dockerfile           # required for build stage
    ├── requirements.txt     # required for Python unit tests
    └── tests/               # required when unit_tests enabled
```

- One subfolder per service in `stages.build.services` (e.g. `api`, `api-users`, `ui`)
- Each service folder needs its own `Dockerfile` (build runs `docker build ./<service>/`)
- `docker-compose.yml` at the **project root** defines how that app deploys — this is separate from `jenkins/docker-compose.yml` (CI infrastructure)

See [projects/README.md](../../projects/README.md) for multi-service examples and stage-by-stage requirements.

### 2. Wire configuration

```bash
./pipeline.sh onboard my-app
```

Or manually set in `config/pipeline.config.yml`:

```yaml
project:
  name: my-app
  root: projects/my-app
```

And in `config/.env`:

```bash
PROJECT_NAME=my-app
PROJECT_ROOT=projects/my-app
```

### 3. Map build services

List Docker contexts under `stages.build.services` (e.g. `api`).

### 4. Validate locally

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

### 5. Create Jenkins job (local demo)

```bash
./pipeline.sh jenkins seed my-app
./pipeline.sh jenkins build my-app
```

For Git-based production Jenkins: **New Item** → Pipeline → SCM → Script Path: `pipeline/Jenkinsfile`.

### 6. First build

Confirm disabled stages skip cleanly in the Jenkins UI.

## Verification

- `./pipeline.sh validate` passes
- `project.root` is `projects/<name>`
- Each service in `stages.build.services` has `<service>/Dockerfile`
- Project-root `docker-compose.yml` present if deploy stages use compose
- Build reaches earliest enabled stage (typically **Build** / **Unit Tests**)
- Disabled stages skipped, not failed

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Stage file not found` | Ensure `pipeline/stages/` exists in workspace |
| Stage runs when disabled | YAML key must match Jenkinsfile (`unit_tests`, not `unit-tests`) |
| Wrong project directory | Set `project.root: projects/<name>` |
| Docker build fails | Verify agent `docker.sock` mount and registry auth |
| Wrong image names | Set `PROJECT_NAME` and `DOCKER_REGISTRY` in `.env` |

## AI-assisted onboarding

Use [SKILL-onboard-project.md](../skills/universal/SKILL-onboard-project.md) in Cursor Agent mode.
