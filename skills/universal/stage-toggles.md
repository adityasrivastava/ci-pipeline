# Stage Toggles

> **Canonical reference:** [SKILL-setup-questions.md](SKILL-setup-questions.md#4-stage-selection-14-stages)

Enable or disable stages in `config/pipeline.config.yml`:

```yaml
stages:
  build:         { enabled: true, services: [api] }
  unit_tests:    { enabled: true }
  code_quality:  { enabled: false }
  security_scan: { enabled: false }
  deploy_prod:   { enabled: false, require_approval: true }
```

Do not delete stage files under `pipeline/stages/` — only toggle `enabled`.

Day-one profile: enable `build`, `unit_tests`, `deploy_dev`; disable security, package, prod until ready.
