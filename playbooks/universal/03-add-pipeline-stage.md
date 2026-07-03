# 03 — Add a Pipeline Stage

Extend the modular stage library while keeping `pipeline.config.yml` as the feature toggle.

## Prerequisites

- Familiarity with [02-onboard-new-project](02-onboard-new-project.md)
- Groovy basics; existing files under `pipeline/stages/`
- `./pipeline.sh validate` passing locally

## Questions to answer

| Question | Skill |
|----------|-------|
| Where in the lifecycle? | [stage-ordering](../skills/stage-ordering.md) |
| Gate deploy or parallel? | [pipeline-gates](../skills/pipeline-gates.md) |
| Per-project config knobs? | [config-schema](../skills/config-schema.md) |
| Warn vs fail on error? | [quality-gates](../skills/quality-gates.md) |

## Steps

```mermaid
flowchart LR
  A[Design] --> B[NN-name.groovy]
  B --> C[config.yml]
  C --> D[Jenkinsfile]
  D --> E[dry-run]
```

### 1. Name and index (manual)

Follow `pipeline/stages/` numbering (e.g. `14-contract-tests.groovy`). Filename kebab-case; YAML key snake_case (`contract_tests`).

### 2. Create Groovy module (manual)

Add `pipeline/stages/14-contract-tests.groovy` with a `call()` closure matching `02-unit-tests.groovy`. Start with `echo` + minimal `sh` block.

### 3. Register in config (manual)

```yaml
  contract_tests:
    enabled: false
    description: API contract tests
    tool: pact
```

### 4. Wire Jenkinsfile (manual)

```groovy
        stage('Contract Tests') {
            when { expression { isStageEnabled('contract_tests') } }
            steps { script { loadStage('14-contract-tests').call() } }
        }
```

### 5. Update validator (manual, if needed)

Bump `STAGE_COUNT` in `scripts/validate-config.sh` when adding files.

### 6. Validate and test

```bash
./pipeline.sh pipeline dry-run
./pipeline.sh validate
```

Set `enabled: true`, commit, push, trigger Jenkins build.

## Verification

- Stage file count matches validator expectation
- Dry-run passes; `enabled: false` skips stage in Jenkins
- `enabled: true` executes in correct order
- Failure behavior matches design (red vs unstable)

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Stage file not found` | Filename must match `loadStage('14-contract-tests')` |
| Stage always runs | YAML key must match `isStageEnabled('contract_tests')` |
| Config not found | Ensure `config/pipeline.config.yml` in checkout |
| Groovy evaluate error | Syntax in `.groovy`; test with `echo` only |
| Validator fails | Update `STAGE_COUNT` threshold |

See `09-e2e-tests.groovy` and `04-security-scan.groovy` for reference patterns.
