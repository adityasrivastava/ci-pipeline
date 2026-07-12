# Pipeline Stages Reference

Every stage is a standalone Groovy module in `pipeline/stages/`. Toggle via `config/pipeline.config.yml`.

For how stages fit into the wider system (config flow, Jenkins loading, project paths), see [ARCHITECTURE.md](ARCHITECTURE.md).

```mermaid
flowchart LR
  CO[00 Checkout] --> BU[01 Build]
  BU --> UT[02 Unit Tests]
  UT --> CQ[03 Code Quality]
  CQ --> SS[04 Security Scan]
  SS --> PK[05 Package]
  PK --> DD[06 Deploy Dev]
  DD --> IT[07 Integration]
  IT --> DS[08 Deploy Staging]
  DS --> E2E[09 E2E Playwright]
  E2E --> DA[10 DAST]
  DA --> DP[11 Deploy Prod]
  DP --> SM[12 Smoke Tests]
  SM --> NT[13 Notify]
```

## Stage catalogue

| # | Stage | Config key | Tools | Default |
|---|-------|------------|-------|---------|
| 00 | Checkout | `checkout` | Git | enabled |
| 01 | Build | `build` | Docker | enabled |
| 02 | Unit Tests | `unit_tests` | Legacy pytest/Jest (host) | **disabled** — tests in build |
| 03 | Code Quality | `code_quality` | Semgrep, SonarQube | enabled |
| 04 | Security Scan | `security_scan` | Trivy, Semgrep, OWASP Dep-Check | enabled |
| 05 | Package & Push | `package` | Docker registry | enabled |
| 06 | Deploy Dev | `deploy_dev` | docker compose | enabled |
| 07 | Integration Tests | `integration` | curl, pytest | enabled |
| 08 | Deploy Staging | `deploy_staging` | docker compose | enabled |
| 09 | E2E Tests | `e2e_tests` | Playwright | enabled |
| 10 | DAST | `dast` | OWASP ZAP | **disabled** |
| 11 | Deploy Prod | `deploy_prod` | docker compose + approval | enabled |
| 12 | Smoke Tests | `smoke_tests` | curl health checks | enabled |
| 13 | Notify | `notify` | Slack webhook | enabled |

## Enable / disable a stage

Edit `config/pipeline.config.yml`:

```yaml
stages:
  dast:
    enabled: false    # skip entirely
  integration:
    enabled: true     # run
```

No code changes needed. The Jenkinsfile `when { expression { isStageEnabled('dast') } }` block handles it.

## Remove a stage permanently

1. Set `enabled: false` in config (soft remove)
2. Delete `pipeline/stages/NN-stage.groovy` (hard remove)
3. Remove the corresponding `stage('...')` block from `pipeline/Jenkinsfile`
4. Run `./pipeline.sh pipeline dry-run`

## Add a new stage

See [playbook: add pipeline stage](../playbooks/universal/03-add-pipeline-stage.md) or [SKILL-add-stage](../skills/universal/SKILL-add-stage.md).

## Stage details

### 00 — Checkout
Checks out SCM, records git commit SHA in `GIT_COMMIT_SHORT`.

### 01 — Build
Builds Docker images for each service in `stages.build.services`. **By default, unit tests run inside each `Dockerfile`** via a `RUN` step (language-agnostic). The stage logs `[build] START` / `SUCCESS` / `FAILED` per service, and **fails immediately** if a test `RUN` returns non-zero (no hang or retry loops).

Set `stages.build.run_tests_in_dockerfile: true` in config (default).

### 02 — Unit Tests (legacy)
Optional **host-side** pytest (Python services with `requirements.txt`) or Jest (`ui/package.json`). **Disabled by default** — prefer Dockerfile `RUN` tests during build. Enable only when `run_tests_in_dockerfile: false`.

### 03 — Code Quality
Runs Semgrep SAST. SonarQube scan when `SONAR_TOKEN` is configured.

### 04 — Security Scan
Trivy container scan per image. Semgrep security rules on source. Fails on `HIGH,CRITICAL` by default.

### 05 — Package & Push
Tags images with build number. Pushes to `DOCKER_REGISTRY` when token is set.

### 06 — Deploy Dev
Deploys via `docker compose` with project name `sample-dev`.

### 07 — Integration Tests
Waits for API health endpoints, runs smoke curl tests.

### 08 — Deploy Staging
Same as dev with project name `sample-staging`.

### 09 — E2E Tests
Runs Playwright from `sample-project/ui/e2e/`. Requires UI and APIs running.

### 10 — DAST
OWASP ZAP baseline scan against staging URL. Disabled by default.

### 11 — Deploy Prod
Requires manual approval (`input` step). Deploys with project name `sample-prod`.

### 12 — Smoke Tests
Post-deploy health checks on prod (or staging fallback).

### 13 — Notify
Sends Slack notification on pipeline completion when webhook is configured.

## Profiles by project size

| Profile | Disabled stages |
|---------|----------------|
| **Minimal** | integration, dast, code_quality (sonar) |
| **Standard** | dast |
| **Enterprise** | none (all enabled) |
