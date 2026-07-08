# Commands Reference

All commands run from the repository root. Primary entry point: `./pipeline.sh`. Optional shortcuts: `make <target>`.

## Primary CLI — pipeline.sh

### Setup, start, and teardown

```bash
./pipeline.sh setup              # First-time: copy .env, start Jenkins, seed job
./pipeline.sh start              # Start Jenkins + seed job + demo app
./pipeline.sh start jenkins      # Start Jenkins and seed demo job only
./pipeline.sh start apps         # Start demo app only (uses PROJECT_ROOT)
./pipeline.sh start sample       # Start full polyglot sample stack
./pipeline.sh teardown           # Stop everything (removes volumes)
./pipeline.sh teardown apps      # Stop apps only (keeps Jenkins)
./pipeline.sh teardown jenkins   # Stop Jenkins only (keeps volumes)
./pipeline.sh validate           # Check config, Docker, stage files
./pipeline.sh help               # Show all commands
```

### Jenkins

```bash
./pipeline.sh jenkins up         # Start Jenkins controller (Docker mode)
./pipeline.sh jenkins down       # Stop Jenkins (keeps volumes/data)
./pipeline.sh jenkins clean      # Stop Jenkins and remove volumes (full reset)
./pipeline.sh jenkins logs       # Tail Jenkins container logs
./pipeline.sh jenkins existing   # Connect agent to existing Jenkins instance
./pipeline.sh jenkins seed       # Create local demo job (no Git)
```

### Teardown

```bash
./pipeline.sh teardown           # Stop everything: apps + deploy stacks + Jenkins (removes volumes)
./pipeline.sh teardown apps      # Stop demo/sample/deploy stacks only (keeps Jenkins)
./pipeline.sh teardown jenkins   # Stop Jenkins only (keeps volumes)
```

### Demo project

```bash
./pipeline.sh demo run           # Start lightweight demo API
./pipeline.sh demo stop          # Stop demo stack
```

### Sample project

```bash
./pipeline.sh sample run         # Build and start api-users, api-products, ui
./pipeline.sh sample stop        # Stop sample stack
```

### Tests

```bash
./pipeline.sh test unit          # pytest for both Python APIs
./pipeline.sh test integration   # API smoke tests (requires sample running)
./pipeline.sh test e2e           # Playwright E2E (starts sample if needed)
```

### Pipeline

```bash
./pipeline.sh pipeline dry-run   # Validate Jenkinsfile + 14 stage files + config
```

## Makefile shortcuts (optional)

| Make target | Delegates to |
|-------------|--------------|
| `make setup` | `./pipeline.sh setup` |
| `make validate` | `./pipeline.sh validate` |
| `make start` | `./pipeline.sh start` |
| `make start-jenkins` | `./pipeline.sh start jenkins` |
| `make start-apps` | `./pipeline.sh start apps` |
| `make jenkins-up` | `./pipeline.sh jenkins up` |
| `make jenkins-down` | `./pipeline.sh jenkins down` |
| `make jenkins-clean` | `./pipeline.sh jenkins clean` |
| `make teardown` | `./pipeline.sh teardown` |
| `make teardown-apps` | `./pipeline.sh teardown apps` |
| `make sample-run` | `./pipeline.sh sample run` |
| `make sample-stop` | `./pipeline.sh sample stop` |
| `make test-unit` | `./pipeline.sh test unit` |
| `make test-e2e` | `./pipeline.sh test e2e` |
| `make test-integration` | `./pipeline.sh test integration` |
| `make pipeline-dry-run` | `./pipeline.sh pipeline dry-run` |

## Docker commands (direct)

```bash
# Jenkins only
cd jenkins && docker compose up -d --build
cd jenkins && docker compose down

# Sample project only
cd sample-project && docker compose up -d --build
cd sample-project && docker compose down

# Full stack with SonarQube
cd jenkins && docker compose --profile full up -d
```

## Python unit tests (direct)

```bash
cd sample-project/api-users
pip install -r requirements-dev.txt
pytest tests/ -v

cd sample-project/api-products
pip install -r requirements-dev.txt
pytest tests/ -v
```

## Playwright E2E (direct)

```bash
cd sample-project
docker compose up -d --build

cd ui
npm install
npx playwright install chromium
E2E_BASE_URL=http://localhost:4200 npx playwright test
```

## Jenkins job setup (manual)

```bash
# After Jenkins is running at http://localhost:8080
# 1. New Item → Pipeline → sample-project
# 2. Pipeline script from SCM → Git → Script Path: sample-project/Jenkinsfile
# 3. Build Now
```

## Environment variables

Key variables in `config/.env`:

```bash
JENKINS_PORT=8080
JENKINS_ADMIN_PASSWORD=changeme
DOCKER_REGISTRY=ghcr.io/myorg
API_USERS_PORT=8001
API_PRODUCTS_PORT=8002
UI_PORT=4200
E2E_BASE_URL=http://localhost:4200
```

## VS Code tasks

Command Palette → **Tasks: Run Task** → select from:
- Pipeline: Setup
- Jenkins: Start / Stop
- Sample: Run / Stop
- Test: Unit / E2E / Integration

## Troubleshooting commands

```bash
./pipeline.sh validate                    # Check structure
docker logs enterprise-jenkins            # Jenkins logs
docker compose -f sample-project/docker-compose.yml ps
curl http://localhost:8001/health
curl http://localhost:8002/health
curl http://localhost:4200/
```

See [07-troubleshoot-pipeline](../playbooks/universal/07-troubleshoot-pipeline.md) for full troubleshooting workflow.
