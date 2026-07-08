# Demo Project

A minimal **build → test → deploy** pipeline demo, run inside **Jenkins**.

## Pipeline stages (Jenkins)

| Stage | What happens |
|-------|----------------|
| **Build** | Container image for the API (`demo-project/api/`) |
| **Unit Tests** | pytest (`/health`, `/api/items`) |
| **Deploy Dev** | `compose up` to dev on port 8090 |

## Quick start (Jenkins demo)

```bash
# Full demo: start Jenkins, seed job, run pipeline, verify deploy
./pipeline.sh demo

# Or step by step
./pipeline.sh setup              # start Jenkins + seed job
./pipeline.sh jenkins build      # trigger build → test → deploy
```

Open Jenkins: http://localhost:8080 → **demo-project** → view stage logs.

Login: `admin` / password in `config/.env`

## After deploy

| Service | URL |
|---------|-----|
| Demo API | http://localhost:8090/api/items |
| Health | http://localhost:8090/health |
| Jenkins job | http://localhost:8080/job/demo-project/ |

## Options

```bash
./pipeline.sh demo --quick       # validate + unit tests only (no Jenkins)
./pipeline.sh demo --no-build    # start Jenkins, seed job; click Build Now manually
./pipeline.sh pipeline run       # run pipeline locally without Jenkins
./pipeline.sh demo stop          # stop deployed app
./pipeline.sh teardown           # stop Jenkins + apps
```

## Config

Stages enabled in `config/pipeline.config.yml`: **build**, **unit_tests**, **deploy_dev**.

Pipeline script: `pipeline/Jenkinsfile.local` (no Git required — project mounted into Jenkins).

For the full polyglot stack (Angular + 2 APIs), see `sample-project/` and `config/pipeline.config.full.yml`.
