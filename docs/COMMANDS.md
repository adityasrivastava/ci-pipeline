# Commands Reference

All commands run from the repository root. Primary entry point: `./pipeline.sh`. Optional shortcuts: `make <target>`.

See [ARCHITECTURE.md](ARCHITECTURE.md) for how CLI commands map to scripts and how they connect to Jenkins and pipeline stages.

## Primary CLI — pipeline.sh

### Setup, start, and teardown

```bash
./pipeline.sh setup              # First-time: copy .env, start Jenkins, seed job
./pipeline.sh start              # Start Jenkins + seed demo job
./pipeline.sh start jenkins      # Start Jenkins and seed demo job only
./pipeline.sh start apps         # Start demo app only (uses PROJECT_ROOT)
./pipeline.sh start sample       # Start full polyglot sample stack
./pipeline.sh clean              # Tear down all stacks, remove volumes, clear reports
./pipeline.sh reset              # Clean + fresh Jenkins setup (start from scratch)
./pipeline.sh reset --reset-env  # Reset also restores config/.env from .env.example
./pipeline.sh teardown           # Stop everything (removes volumes)
./pipeline.sh teardown apps      # Stop apps only (keeps Jenkins)
./pipeline.sh teardown jenkins   # Stop Jenkins only (keeps volumes)
./pipeline.sh validate           # Check config, Docker, stage files
./pipeline.sh onboard <name>     # Wire projects/<name>/ into config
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
./pipeline.sh jenkins remove <name>  # Delete a local Jenkins job (keeps projects/<name>/)
```

### Clean and reset

```bash
./pipeline.sh clean              # Stop everything, remove volumes, clear reports/ (Jenkins stays down)
./pipeline.sh reset              # Clean + run setup (fresh Jenkins + seeded demo job)
./pipeline.sh reset --reset-env  # Also reset config/.env (backs up existing to .env.bak.*)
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
./pipeline.sh onboard <name>     # Point config at projects/<name>/ and validate
./pipeline.sh onboard <name> --from-template --seed --build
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
| `make clean` | `./pipeline.sh clean` |
| `make reset` | `./pipeline.sh reset` |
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

## Cursor slash commands

In Cursor Agent chat, type `/` and pick a project command:

| Command | File | Use when |
|---------|------|----------|
| `/onboard-project` | `.cursor/commands/onboard-project.md` | Wire a new app under `projects/<name>/` |
| `/start-pipeline` | `.cursor/commands/start-pipeline.md` | Start Jenkins, apps, seed jobs, validate |
| `/start` | `.cursor/commands/start.md` | Shortcut alias — same as start-pipeline |
| `/clean-teardown` | `.cursor/commands/clean-teardown.md` | Full clean/teardown workflow with scope questions |
| `/reset` | `.cursor/commands/reset.md` | Shortcut alias — start from scratch (same as clean-teardown) |

Start commands run `./pipeline.sh setup` or `./pipeline.sh start` after confirming scope. Reset commands run `./pipeline.sh clean` or `./pipeline.sh reset`.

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
