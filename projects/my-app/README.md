# my-app

FastAPI sample app onboarded into the enterprise CI/CD pipeline.

## Enabled stages

- `build` — Docker image for `api`
- `unit_tests` — pytest (`api/tests/`)
- `deploy_dev` — docker-compose deploy to local dev

## Local commands

```bash
./pipeline.sh onboard my-app
./pipeline.sh jenkins seed my-app
./pipeline.sh jenkins build my-app
```

## Jenkins

- Job URL: http://localhost:8080/job/my-app/
- Trigger: `./pipeline.sh jenkins build my-app`

## API (after deploy)

- Health: http://localhost:8090/health
- Items: http://localhost:8090/api/items
