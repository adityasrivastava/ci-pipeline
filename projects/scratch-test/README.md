# Project Template

Copy this folder to `projects/<your-project-name>/` and customize. Onboarding creates `pipeline.config.yml` in the project folder automatically.

```bash
cp -r projects/_template projects/my-app
./pipeline.sh onboard my-app --seed --build
```

## Required structure

```
projects/my-app/
├── docker-compose.yml     # your app's deploy (not jenkins/docker-compose.yml)
└── api/                   # rename or add folders to match stages.build.services
    ├── Dockerfile         # build image + run unit tests (RUN step)
    ├── requirements.txt
    ├── requirements-dev.txt
    └── tests/
        └── test_api.py
```

## Unit tests in Dockerfile (default)

Tests run during `docker build` — **language-agnostic**, no separate `unit_tests` stage, no extra image:

```dockerfile
RUN echo "=== [unit-test] START ===" && \
    python -m pytest tests/ -v --tb=short && \
    echo "=== [unit-test] PASSED ==="
```

Swap the command for your stack (`go test ./...`, `npm test`, `mvn -B test`, etc.). Non-zero exit fails the build immediately.

## Required files

| File | When required |
|------|---------------|
| `<service>/Dockerfile` | Always — includes test `RUN` step |
| `<service>/tests/` | Test sources executed in Dockerfile |
| `<service>/requirements-dev.txt` | Test dependencies (Python example) |
| `docker-compose.yml` | When `deploy_dev.method: docker-compose` |

## docker-compose is per project

`docker-compose.yml` in this folder deploys **this application only**. The Jenkins stack uses a separate file at `jenkins/docker-compose.yml`.

## Jenkins

After onboarding:

```bash
./pipeline.sh jenkins seed my-app
./pipeline.sh jenkins build my-app
```

Job URL: http://localhost:8080/job/my-app/

See [projects/README.md](../README.md) for the full structure reference.
