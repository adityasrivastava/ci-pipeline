# 01 — First-Time Setup

Bring up Jenkins in Docker, create local configuration, and confirm the enterprise pipeline framework is ready.

## Prerequisites

- macOS or Linux with **Docker Desktop** (or Docker Engine + Compose v2)
- **Git**, **curl**, **Python 3** (for local unit tests)
- Ports **8080** (Jenkins), **50000** (agent), **4200/8001/8002** (sample app) available
- Clone of this repository

## Questions to answer

Answer these before running setup. Use the linked skills for detailed guidance.

| Question | Skill |
|----------|-------|
| Docker or existing Jenkins? | [jenkins-deployment-mode](../skills/jenkins-deployment-mode.md) |
| Which registry and credentials? | [container-registry](../skills/container-registry.md) |
| Required security stages for your org? | [security-gates](../skills/security-gates.md) |
| SonarQube / Slack integration needed? | [quality-and-notify](../skills/quality-and-notify.md) |

## Steps

```mermaid
flowchart LR
  A[Clone repo] --> B[./pipeline.sh setup]
  B --> C[Edit config/.env]
  C --> D[./pipeline.sh validate]
  D --> E[Jenkins UI login]
  E --> F[Trigger sample job]
```

### 1. Clone and enter the repo

```bash
git clone <repo-url> ci-pipeline && cd ci-pipeline
chmod +x pipeline.sh scripts/*.sh
```

### 2. Run automated setup

```bash
./pipeline.sh setup
```

This copies `config/.env.example` → `config/.env`, builds Jenkins (`jenkins/Dockerfile`), starts `docker compose`, and seeds the sample Multibranch job.

### 3. Customize configuration (manual)

Edit `config/.env`:

- Change `JENKINS_ADMIN_PASSWORD` from `changeme`
- Set `DOCKER_REGISTRY`, `PROJECT_NAME`, and notification webhooks if applicable
- For corporate Jenkins, set `JENKINS_MODE=existing` and `JENKINS_URL` (see playbook 02)

Review `config/pipeline.config.yml` — disable stages you do not need (`enabled: false`).

### 4. Validate locally

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

### 5. Access Jenkins (manual)

1. Open `http://localhost:8080` (or `JENKINS_PORT`)
2. Log in with `JENKINS_ADMIN_USER` / `JENKINS_ADMIN_PASSWORD`
3. Confirm the **sample-project** job appears under the seeded folder

### 6. Optional — start sample stack

```bash
./pipeline.sh sample run
```

## Verification

| Check | Expected |
|-------|----------|
| `./pipeline.sh validate` | `Validation passed` |
| `curl -sf http://localhost:8080/login` | HTTP 200 |
| `docker ps` | `enterprise-jenkins` running |
| Jenkins → sample job | Build can be queued |
| `./pipeline.sh sample run` | UI at `http://localhost:4200` |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Port 8080 in use | Change `JENKINS_PORT` in `.env`, run `./pipeline.sh jenkins down` then `up` |
| Jenkins never becomes ready | `./pipeline.sh jenkins logs`; wait up to 5 min on first boot |
| `config/.env` missing | Re-run `./pipeline.sh setup` or `cp config/.env.example config/.env` |
| Seed job skipped | Wait for Jenkins init, then re-run `scripts/seed-sample-job.sh` |
| Docker permission denied | Add user to `docker` group or run Docker Desktop |

Stop Jenkins when finished: `./pipeline.sh jenkins down`.
