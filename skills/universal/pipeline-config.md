# Pipeline Configuration

> **Canonical reference:** [SKILL-setup-questions.md](SKILL-setup-questions.md) and [SKILL-onboard-project.md](SKILL-onboard-project.md)

## Key files

| File | Purpose |
|------|---------|
| `projects/<name>/pipeline.config.yml` | Per-project `project.name`, `project.root`, stage `enabled` flags |
| `config/pipeline.config.yml` | Global fallback for repo-root demos (`demo-project`, `sample-project`) |
| `config/.env` | `PROJECT_NAME`, `PROJECT_ROOT`, registry, secrets |

## Project root convention

Onboarded apps use `projects/<name>/`:

```yaml
project:
  name: my-app
  root: projects/my-app
```

## Stage toggles

Disable unused stages with `enabled: false`. YAML keys must match Jenkinsfile (`unit_tests`, not `unit-tests`).

See stage table in [SKILL-setup-questions.md](SKILL-setup-questions.md#4-stage-selection-14-stages).
