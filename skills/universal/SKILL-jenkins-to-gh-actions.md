## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Migrate Jenkins Pipeline → GitHub Actions

Convert the enterprise modular Jenkins framework (`pipeline/stages/*.groovy`, `config/pipeline.config.yml`) into `.github/workflows/ci.yml`.

## When to Use

- Moving CI/CD to GitHub-hosted runners
- Hybrid model: GHA for CI, Jenkins for CD only
- Decommissioning self-hosted Jenkins agents

## Reverse Mapping

| Jenkins framework | GitHub Actions |
|-------------------|----------------|
| `pipeline/Jenkinsfile` stages | `jobs` with `needs` dependencies |
| `isStageEnabled('key')` | `if:` reading workflow inputs or vars |
| `config/pipeline.config.yml` | Workflow `env:` + config file |
| `loadStage('NN-name').call()` | Job `steps` or composite action |
| `withCredentials` | `${{ secrets.NAME }}` |
| `config/.env` | Repository Variables + Secrets |
| `agent any` | `runs-on: ubuntu-latest` |
| `post { always { notify } }` | Final job with `if: always()` |

## Step-by-Step Process

### 1. Read current pipeline config

Parse `config/pipeline.config.yml` — only generate GHA jobs for stages where `enabled: true`.

| Stage key | GHA job ID |
|-----------|------------|
| `build` | `build` |
| `unit_tests` | `unit-tests` |
| `code_quality` | `code-quality` |
| `security_scan` | `security-scan` |
| `package` | `package-push` |
| `deploy_dev` | `deploy-dev` |
| `integration` | `integration-tests` |
| `deploy_staging` | `deploy-staging` |
| `e2e_tests` | `e2e-tests` |
| `dast` | `dast` |
| `deploy_prod` | `deploy-prod` |
| `smoke_tests` | `smoke-tests` |
| `notify` | `notify` |

### 2. Extract shell from stage Groovy files

Copy `sh """ ... """` bodies into GHA `run:` blocks. Replace Jenkins env vars:

| Jenkins | GHA |
|---------|-----|
| `${env.DOCKER_REGISTRY}` | `${{ vars.DOCKER_REGISTRY }}` |
| `${env.PROJECT_NAME}` | `${{ vars.PROJECT_NAME }}` |
| `${env.IMAGE_TAG}` | `${{ github.run_number }}` |
| `${WORKSPACE}/sample-project` | `${{ github.workspace }}/sample-project` |

### 3. Scaffold workflow file

```yaml
name: CI/CD Pipeline
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

env:
  DOCKER_REGISTRY: ghcr.io/myorg
  PROJECT_NAME: sample-project

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build images
        run: |
          # content from 01-build.groovy
```

Chain jobs with `needs:` mirroring Jenkins stage order.

### 4. Translate credentials

| Jenkins credential ID | GHA secret |
|-----------------------|------------|
| `docker-registry-token` | `DOCKER_REGISTRY_TOKEN` |
| `sonar-token` | `SONAR_TOKEN` |
| `git-credentials` | `GITHUB_TOKEN` or PAT |
| `slack-webhook` | `SLACK_WEBHOOK_URL` |

### 5. Replicate conditional stages

```yaml
dast:
  if: vars.DAST_ENABLED == 'true'
  needs: [deploy-staging]
```

### 6. Handle Docker-specific stages

- **Build/push**: `docker/build-push-action@v6` + `docker/login-action`.
- **Trivy/Semgrep/ZAP**: Official actions or `docker run` matching stage commands.
- **Playwright**: `npx playwright install --with-deps`.

### 7. Deploy stages and approvals

Map `require_approval: true` to GitHub Environments with protection rules and required reviewers.

### 8. Notifications

```yaml
notify:
  if: always()
  needs: [smoke-tests]
  steps:
    - uses: slackapi/slack-github-action@v2
      if: failure()
      with:
        webhook: ${{ secrets.SLACK_WEBHOOK_URL }}
```

Match `notify.on_success` / `notify.on_failure` from config.

## Validation Checklist

- [ ] Every enabled Jenkins stage has a GHA job
- [ ] Job `needs` graph matches stage ordering
- [ ] Secrets and variables mirror `config/.env`
- [ ] E2E job receives `E2E_BASE_URL` after staging deploy
- [ ] Prod deploy uses environment protection

## Deliverables

1. `.github/workflows/ci.yml` (optional `deploy.yml`)
2. Credential mapping documentation
3. Parity test: compare Jenkins vs GHA build on same commit
