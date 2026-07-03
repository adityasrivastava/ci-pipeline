# 02 — Onboard a New Project

Wire a new repository into the shared Jenkins pipeline without forking stage logic.

## Prerequisites

- Completed [01-first-time-setup](01-first-time-setup.md)
- Jenkins running (`./pipeline.sh jenkins up`)
- Git remote access and Jenkins credentials configured
- Project builds with Docker (or can adapt to stage modules)

## Questions to answer

| Question | Skill |
|----------|-------|
| Monorepo or multi-service layout? | [project-structure](../skills/project-structure.md) |
| Which stages apply on day one? | [stage-selection](../skills/stage-selection.md) |
| Per-environment deploy targets? | [deploy-environments](../skills/deploy-environments.md) |
| Shared library vs inline Jenkinsfile? | [jenkinsfile-patterns](../skills/jenkinsfile-patterns.md) |

## Steps

```mermaid
flowchart TD
  A[Copy config] --> B[Thin Jenkinsfile]
  B --> C[pipeline.config.yml]
  C --> D[Jenkins job]
  D --> E[dry-run + build]
```

### 1. Create project config (manual)

```bash
mkdir -p config
cp <framework-repo>/config/.env.example config/.env
cp <framework-repo>/config/pipeline.config.yml config/pipeline.config.yml
```

Set `project.name`, disable unneeded stages (`enabled: false`), and configure `PROJECT_NAME` / registry in `.env`.

### 2. Add thin Jenkinsfile (manual)

Mirror `sample-project/Jenkinsfile` — load shared root pipeline via `@Library('pipeline-shared-lib') _` and `load(rootPipeline)`.

### 3. Map build services (manual)

List Docker contexts under `stages.build.services` (e.g. `api-users`, `api-products`, `ui`).

### 4. Validate locally

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

### 5. Create Jenkins job (manual)

**New Item** → Multibranch Pipeline → Git URL + `GIT_CREDENTIALS_ID` → Script Path: `Jenkinsfile` → Scan now.

### 6. First build

Trigger **Build Now**; confirm disabled stages skip cleanly in Blue Ocean.

## Verification

- `./pipeline.sh validate` passes with project `.env`
- Build reaches earliest enabled stage (typically **Build** / **Unit Tests**)
- Disabled stages skipped, not failed
- **Package** tags images with `BUILD_NUMBER` when enabled

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Shared pipeline not found` | Copy or submodule `pipeline/`; fix workspace path |
| Stage runs when disabled | YAML key must match Jenkinsfile (`unit_tests`, not `unit-tests`) |
| Git clone fails | Add credentials; match `GIT_CREDENTIALS_ID` |
| Docker build fails | Verify agent `docker.sock` mount and registry auth |
| Wrong image names | Set `PROJECT_NAME` and `DOCKER_REGISTRY` in `.env` |
