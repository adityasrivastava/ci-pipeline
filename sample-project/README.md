# Sample Project

Hello World sample for the Enterprise CI/CD Pipeline framework.

## Services

| Service | Port | Description |
|---------|------|-------------|
| api-users | 8001 | FastAPI users microservice |
| api-products | 8002 | FastAPI products microservice |
| ui | 4200 | Angular UI |

## Quick Start

```bash
# From repo root
./pipeline.sh sample run

# Open UI
open http://localhost:4200

# Run unit tests
./pipeline.sh test unit

# Run E2E tests (Playwright)
./pipeline.sh test e2e
```

## API Endpoints

- `GET /health` — health check (both APIs + UI)
- `GET /api/users` — list users
- `GET /api/products` — list products
