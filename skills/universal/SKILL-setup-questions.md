## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Project Onboarding Questionnaire

Use this questionnaire when onboarding a new repository into the enterprise Jenkins CI/CD pipeline framework. Collect answers before editing `config/pipeline.config.yml`, `config/.env`, or stage modules under `pipeline/stages/`.

## When to Use

- New project adopting the shared pipeline
- Migrating from GitHub Actions, GitLab CI, or a legacy Jenkinsfile
- Re-scoping stages after a major architecture change

## 1. Project Identity

| Question | Config / env key | Example |
|----------|------------------|---------|
| Project name? | `project.name`, `PROJECT_NAME` | `billing-service` |
| Primary language(s)? | `project.language` | `python`, `node`, `polyglot` |
| Monorepo services? | `stages.build.services` | `api-users`, `api-products`, `ui` |
| Repo URL and default branch? | `GIT_BRANCH`, `GIT_CREDENTIALS_ID` | `main` |
| Project root in repo? | `project.root`, `PROJECT_ROOT` | `projects/my-app` |

## 2. Jenkins Deployment Mode

| Question | Options | Config impact |
|----------|---------|---------------|
| Jenkins hosting? | **Docker** (`./pipeline.sh jenkins up`) or **Existing** (`jenkins existing`) | `JENKINS_MODE` in `config/.env` |
| Jenkins URL? | `http://localhost:8080` or corporate URL | `JENKINS_URL` |
| Agent name? | `docker-agent` | `JENKINS_AGENT_NAME` |
| Shared library? | `@Library('pipeline-shared-lib')` | `jenkins/casc/jenkins.yml` |

## 3. Container Registry

| Question | Notes |
|----------|-------|
| Registry host? | `ghcr.io/myorg`, ECR, ACR — set `DOCKER_REGISTRY` |
| Auth method? | Token → Jenkins credential `docker-registry-token` |
| Image naming? | `{registry}/{project}-{service}:{tag}` |
| Sign images? | `package.sign_images` in config |

## 4. Stage Selection (14 stages)

For each stage ask: **needed?** **enabled now?** **blocking or advisory?**

| # | Config key | Stage file | Default | Ask |
|---|------------|------------|---------|-----|
| 00 | `checkout` | `00-checkout.groovy` | on | SCM type, credentials |
| 01 | `build` | `01-build.groovy` | on | Services, Dockerfile paths |
| 02 | `unit_tests` | `02-unit-tests.groovy` | on | pytest/Jest, coverage gate |
| 03 | `code_quality` | `03-code-quality.groovy` | on | Semgrep, SonarQube host |
| 04 | `security_scan` | `04-security-scan.groovy` | on | SAST/SCA/container, fail threshold |
| 05 | `package` | `05-package.groovy` | on | Push all branches or main only? |
| 06 | `deploy_dev` | `06-deploy-dev.groovy` | on | docker-compose, k8s, ECS |
| 07 | `integration` | `07-integration-tests.groovy` | on | API framework, dev URL |
| 08 | `deploy_staging` | `08-deploy-staging.groovy` | on | Staging URL |
| 09 | `e2e_tests` | `09-e2e-tests.groovy` | on | Playwright browser, base URL |
| 10 | `dast` | `10-dast.groovy` | off | Enable ZAP for regulated apps |
| 11 | `deploy_prod` | `11-deploy-prod.groovy` | on | Rolling vs blue-green, approval |
| 12 | `smoke_tests` | `12-smoke-tests.groovy` | on | Post-prod health endpoints |
| 13 | `notify` | `13-notify.groovy` | on | Slack, success/failure policy |

Disable unused stages with `enabled: false` — do not delete stage files.

## 5. Security & Compliance

| Question | Maps to |
|----------|---------|
| Fail on HIGH/CRITICAL CVEs? | `security_scan.fail_on_severity` |
| OWASP Dependency-Check? | `OWASP_DEPENDENCY_CHECK_ENABLED` |
| DAST before prod? | `dast.enabled: true` |
| SonarQube quality gate blocking? | `code_quality.sonarqube.quality_gate` |

## 6. Deployment Environments

| Environment | URL / namespace | Method | Approval |
|-------------|-----------------|--------|----------|
| dev | | docker-compose / k8s | auto |
| staging | `STAGING_URL`, `E2E_BASE_URL` | | optional |
| prod | | rolling / blue-green | required |

## 7. Notifications

- Slack webhook (`SLACK_WEBHOOK_URL`)?
- Notify on failure only (`notify.on_failure: true`) or also success?
- Pipeline timeout (default 60 min in `pipeline/Jenkinsfile`)?

## Onboarding Checklist

1. Place application code under `projects/<name>/` (copy from `projects/_template/` or your existing app).
2. Copy `config/.env.example` → `config/.env` and fill answers above.
3. Update `config/pipeline.config.yml` (`project.name`, `project.root: projects/<name>`, `stages.*.enabled`).
4. Run `./pipeline.sh onboard <name>` or `./pipeline.sh validate` then `./pipeline.sh pipeline dry-run`.
5. Run `./pipeline.sh setup` (Docker) or `./pipeline.sh jenkins existing`.
6. Trigger test build: `./pipeline.sh jenkins seed <name>` then `./pipeline.sh jenkins build <name>`.

For the full onboarding workflow, prefer [SKILL-onboard-project.md](SKILL-onboard-project.md).

## Output Template for AI

```yaml
project:
  name: <name>
  root: projects/<name>
  language: <language>
stages:
  <stage_key>:
    enabled: <true|false>
```

List Jenkins credentials, registry permissions, and stage customizations required.
