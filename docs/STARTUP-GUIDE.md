# Startup Guide

Get the Enterprise CI/CD Pipeline framework running in under 10 minutes.

> **New here?** Read [ARCHITECTURE.md](ARCHITECTURE.md) first for a visual map of config → CLI → Jenkins → stages → `projects/`.

## Prerequisites

- Docker Desktop (or Docker Engine + Compose)
- Git
- Node.js 20+ (for local E2E dev)
- Python 3.12+ (for local unit tests)
- 8 GB RAM minimum (Jenkins + sample stack)

## Step 1: Clone and configure

```bash
git clone <your-repo-url> ci-pipeline
cd ci-pipeline
cp config/.env.example config/.env
```

Edit `config/.env` — at minimum set:
- `JENKINS_ADMIN_PASSWORD` (change from default)
- `DOCKER_REGISTRY` (your container registry)
- `PROJECT_NAME` (your project name)

## Step 2: Validate

```bash
./pipeline.sh validate
```

This checks Docker, config files, and all 14 stage modules exist.

## Step 3: Start Jenkins

```bash
./pipeline.sh setup
# or if .env already exists:
./pipeline.sh jenkins up
```

Open Jenkins: http://localhost:8080  
Login: credentials from `config/.env`

```mermaid
flowchart LR
  A[./pipeline.sh setup] --> B[Copy .env]
  B --> C[docker compose up]
  C --> D[Jenkins ready :8080]
  D --> E[Create Pipeline job]
```

## Step 4: Run demo project (fast — recommended)

```bash
./pipeline.sh demo run
```

| Service | URL |
|---------|-----|
| Demo API | http://localhost:8090/api/items |
| Health | http://localhost:8090/health |

For the full polyglot stack (Angular + 2 APIs), use `./pipeline.sh sample run` with `config/pipeline.config.full.yml`. See [DEMO-PERFORMANCE.md](DEMO-PERFORMANCE.md) for timing details.

## Step 5: Run tests locally

```bash
./pipeline.sh test unit          # pytest for both APIs
./pipeline.sh test integration   # API smoke tests
./pipeline.sh test e2e           # Playwright against UI
```

## Step 6: Configure stages for your project

Edit `config/pipeline.config.yml`:

```yaml
stages:
  integration:  { enabled: false }  # small project: skip
  dast:         { enabled: false }  # enable for regulated
  deploy_prod:  { enabled: true, require_approval: true }
```

## Step 7: Create Jenkins Pipeline job

### Local demo (no Git) — recommended

Jenkins mounts this project at `/workspace/ci-pipeline`. No Git remote or SCM setup needed.

```bash
./pipeline.sh jenkins seed
```

Then open http://localhost:8080/job/demo-project/ and click **Build Now**.

**Manual UI setup** (if seed fails):

1. Jenkins → **New Item** → name: `sample-project` → type: **Pipeline** → OK
2. Under **Pipeline**:
   - **Definition:** `Pipeline script` (not "Pipeline script from SCM")
   - **Script:** paste contents of `pipeline/Jenkinsfile.local`
3. **Save** → **Build Now**

### Git-based setup (production)

1. Jenkins → New Item → Pipeline → `sample-project`
2. Pipeline script from SCM → Git
3. Script Path: `pipeline/Jenkinsfile`
4. Build Now

## Using existing Jenkins

```bash
# In config/.env:
JENKINS_MODE=existing
JENKINS_URL=https://jenkins.mycompany.com
JENKINS_AGENT_SECRET=<from Jenkins UI>

./pipeline.sh jenkins existing
```

## Next steps

- [Architecture overview](ARCHITECTURE.md) — how config, Jenkins, and stages connect
- [Onboard your project](../playbooks/universal/02-onboard-new-project.md)
- [Stage reference](STAGES.md)
- [All commands](COMMANDS.md)
- [AI-assisted setup](../skills/universal/SKILL-setup-questions.md)
