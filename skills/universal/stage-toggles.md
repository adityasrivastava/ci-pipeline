# Stage Toggles

> **Canonical reference:** [SKILL-setup-questions.md](SKILL-setup-questions.md#4-stage-selection-14-stages)

Enable or disable stages in `config/pipeline.config.yml`:

```yaml
project:
  tests:
    enabled: true   # false — skip all unit testing for this project

stages:
  build:
    enabled: true
    run_tests_in_dockerfile: true   # false — no test RUN in Dockerfile
    services: [api]
  unit_tests:
    enabled: true                   # false — skip Unit Tests Jenkins stage
  code_quality:
    enabled: false
  security_scan:
    enabled: false
  deploy_prod:
    enabled: false
    require_approval: true
```

Do not delete stage files under `pipeline/stages/` — only toggle `enabled`.

### Test disable matrix

| Setting | Effect |
|---------|--------|
| `project.tests.enabled: false` | Master off — skips Unit Tests stage; no Dockerfile test gate expected |
| `stages.unit_tests.enabled: false` | Skips Unit Tests stage only |
| `stages.build.run_tests_in_dockerfile: false` | Build does not expect test `RUN` in Dockerfile |

Day-one **with tests**: `build` + `unit_tests` + `deploy_dev`.

Day-one **without tests**: `build` + `deploy_dev`, `project.tests.enabled: false`.

See [config/pipeline.config.no-tests.example.yml](../../config/pipeline.config.no-tests.example.yml).
