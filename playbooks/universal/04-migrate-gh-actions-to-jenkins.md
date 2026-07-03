# 04 — Migrate GitHub Actions to Jenkins

Map `.github/workflows` to the enterprise Jenkins stage model and `pipeline.sh` tooling.

## Prerequisites

- [01-first-time-setup](01-first-time-setup.md) complete
- Inventory of `.github/workflows/*.yml`
- Secrets documented (registry, Sonar, Slack)
- Jenkins hosting decision: Docker or existing controller

## Questions to answer

| Question | Skill |
|----------|-------|
| GHA job → stage mapping? | [gha-to-jenkins-mapping](../skills/gha-to-jenkins-mapping.md) |
| Reusable workflows → shared lib? | [jenkins-shared-library](../skills/jenkins-shared-library.md) |
| Self-hosted runners vs Docker? | [jenkins-agents](../skills/jenkins-agents.md) |
| Matrix builds needed? | [matrix-builds](../skills/matrix-builds.md) |

## Steps

```mermaid
flowchart TB
  W[GHA workflows] --> M[Stage mapping]
  M --> C[config/.env secrets]
  C --> J[Jenkins Multibranch]
  J --> P[Parity period]
```

### 1. Audit workflows (manual)

| GitHub Actions | Jenkins stage |
|--------------|---------------|
| checkout | `checkout` |
| docker build | `build` |
| pytest / npm test | `unit_tests` |
| semgrep / trivy | `security_scan` |
| docker push | `package` |
| deploy jobs | `deploy_*` |
| Playwright | `e2e_tests` |

### 2. Port secrets to `.env` (manual)

Map `GITHUB_TOKEN` → `DOCKER_REGISTRY_TOKEN`, `SONAR_TOKEN`, `SLACK_WEBHOOK` → framework vars. Store in Jenkins Credentials for CI.

### 3. Enable stages in `pipeline.config.yml` (manual)

Mirror GHA scope; disable stages with no equivalent initially.

### 4. Bootstrap and validate

```bash
./pipeline.sh setup
./pipeline.sh validate
./pipeline.sh test unit
./pipeline.sh test e2e
```

### 5. Onboard repo

Follow [02-onboard-new-project](02-onboard-new-project.md): thin `Jenkinsfile`, Multibranch job.

### 6. Parallel run and cutover (manual)

Keep GHA as `workflow_dispatch` only until Jenkins parity. Then disable workflows and point branch protection to Jenkins status.

## Verification

- Jenkins artifacts match GHA (images, test reports)
- Security severity gates align with former `fail-on` rules
- `./pipeline.sh pipeline dry-run` passes on migrated branch
- Prod deploy retains approval gate

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Cache misses | Jenkins job caches or pre-built base images |
| Shallow checkout | Tune `00-checkout.groovy` clone depth |
| OIDC cloud deploy | Replace with Jenkins-stored role credentials |
| Playwright missing | Mirror `run-e2e.sh` in `09-e2e-tests.groovy` |
| Slower than GHA | Dedicated agents per [jenkins-agents](../skills/jenkins-agents.md) |
