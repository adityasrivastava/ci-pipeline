## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Migrate GitHub Actions → Jenkins Pipeline

Convert `.github/workflows/*.yml` into the modular enterprise Jenkins framework (`pipeline/Jenkinsfile` + `pipeline/stages/*.groovy` + `config/pipeline.config.yml`).

## When to Use

- Replacing GitHub Actions with self-hosted Jenkins
- Standardizing disparate workflow YAML into the shared 14-stage model
- Keeping GitHub as SCM while Jenkins runs CI/CD

## Migration Mapping

| GitHub Actions concept | Jenkins equivalent |
|------------------------|-------------------|
| `on: push/pull_request` | Jenkins multibranch + webhooks |
| `jobs.<id>` | `pipeline/stages/NN-<name>.groovy` |
| `needs:` | Stage order in `pipeline/Jenkinsfile` |
| `runs-on: ubuntu-latest` | `agent any` or Docker agent |
| `env:` block | `environment {}` or `config/.env` |
| `secrets.*` | Jenkins credentials + `withCredentials` |
| `steps: - uses:` | `sh` blocks in stage closure |
| `matrix:` | Groovy `parallel` or `each` |
| `if:` condition | `when { expression { isStageEnabled('key') } }` |
| `cache:` | Jenkins `cache()` or Docker layer cache |
| `artifacts:` | `archiveArtifacts` in stage |

## Step-by-Step Process

### 1. Inventory existing workflows

For each `.github/workflows/*.yml` extract: triggers, jobs + `needs` graph, runners, secrets, env vars, and every `uses:` action.

### 2. Map jobs to framework stages

| Typical GHA job | Target stage |
|-----------------|--------------|
| checkout | `00-checkout.groovy` |
| build / compile | `01-build.groovy` |
| test / pytest / jest | `02-unit-tests.groovy` |
| lint / sonar / semgrep | `03-code-quality.groovy` |
| security / trivy / snyk | `04-security-scan.groovy` |
| push image / release | `05-package.groovy` |
| deploy dev | `06-deploy-dev.groovy` |
| integration / API tests | `07-integration-tests.groovy` |
| deploy staging | `08-deploy-staging.groovy` |
| playwright / cypress | `09-e2e-tests.groovy` |
| zap / dast | `10-dast.groovy` |
| deploy prod | `11-deploy-prod.groovy` |
| health check | `12-smoke-tests.groovy` |
| slack notify | `13-notify.groovy` |

Unmapped jobs → new stage module (see `SKILL-add-stage.md`).

### 3. Translate GHA steps to Groovy

**GitHub Actions:**

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version: '3.12' }
      - run: pip install -r requirements.txt && pytest tests/
```

**Jenkins (`02-unit-tests.groovy` pattern):**

```groovy
return {
    echo '=== Stage: Unit Tests ==='
    dir("${WORKSPACE}/api-users") {
        sh 'pip3 install -r requirements.txt && python3 -m pytest tests/ -v'
    }
}
```

### 4. Convert secrets and env

| GHA | Jenkins |
|-----|---------|
| `${{ secrets.DOCKER_TOKEN }}` | `credentialsId: 'docker-registry-token'` |
| `${{ vars.REGISTRY }}` | `env.DOCKER_REGISTRY` from `config/.env` |
| `environment: production` | `deploy_prod.require_approval: true` |

### 5. Configure stage toggles

Set `enabled: true/false` per migrated capability in `config/pipeline.config.yml`. Disable stages your GHA workflow never had (e.g. `dast`) until ready.

### 6. Wire project Jenkinsfile

```groovy
@Library('pipeline-shared-lib') _
node {
    load "${WORKSPACE}/pipeline/Jenkinsfile"
}
```

### 7. Validate and compare

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh test unit
```

Run Jenkins build on same branch. Compare image tags, test counts, scan reports.

## Common Pitfalls

- **Action version pins** — Pin Docker image tags explicitly (`aquasec/trivy:0.58.0`).
- **`GITHUB_TOKEN` permissions** — Replace with Jenkins credentials scoped to registry/SCM.
- **Path filters** — Configure in Multibranch → Path restriction.
- **Reusable workflows** — Inline into stage modules or shared Groovy library.
- **Concurrency** — `disableConcurrentBuilds()` already in root Jenkinsfile.

## Deliverables

1. Updated `config/pipeline.config.yml` with correct `enabled` flags.
2. Modified stage `.groovy` files with translated `run:` shell commands.
3. `config/.env` populated from GHA `env:` and org variables.
4. Migration notes: unmapped features, credential setup, trigger differences.
