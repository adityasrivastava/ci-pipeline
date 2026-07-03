# 06 — Run Sample End-to-End Tests

Run the sample stack (Python APIs + Angular UI + Playwright) locally before relying on Jenkins **E2E Tests**.

## Prerequisites

- Docker running; [01-first-time-setup](01-first-time-setup.md) done
- Ports 4200, 8001, 8002 free
- Node.js 18+ for Playwright (`scripts/run-e2e.sh`)
- Optional: Python 3 for unit tests

## Questions to answer

| Question | Skill |
|----------|-------|
| Local Docker vs staging URL? | [e2e-targets](../skills/e2e-targets.md) |
| Headed vs headless debug? | [playwright-debug](../skills/playwright-debug.md) |
| CI browser install? | [playwright-ci](../skills/playwright-ci.md) |
| API deps for UI tests? | [sample-architecture](../skills/sample-architecture.md) |

## Steps

```mermaid
sequenceDiagram
  participant CLI as pipeline.sh
  participant S as sample stack
  participant PW as Playwright
  CLI->>S: sample run
  CLI->>PW: test e2e
  PW->>S: browser + API checks
```

### 1. Validate config

```bash
./pipeline.sh validate
```

Confirm `E2E_BASE_URL` and API URLs in `config/.env` (defaults: 4200, 8001, 8002).

### 2. Start stack

```bash
./pipeline.sh sample run
curl -sf http://localhost:8001/health
curl -sf http://localhost:4200/
```

### 3. Baseline tests

```bash
./pipeline.sh test unit
./pipeline.sh test integration
```

### 4. Run Playwright

```bash
./pipeline.sh test e2e
```

Specs live in `sample-project/ui/e2e/tests/`. Review HTML report on failure.

### 5. Tear down

```bash
./pipeline.sh sample stop
```

## Verification

| Check | Expected |
|-------|----------|
| APIs `:8001` / `:8002` | `/health` OK |
| UI `:4200` | Renders users/products |
| `./pipeline.sh test e2e` | Exit 0 |
| Jenkins `e2e_tests` stage | Matches local result |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Connection refused :4200 | `./pipeline.sh sample run`; `docker compose ps` |
| Browser not found | `cd sample-project/ui/e2e && npx playwright install chromium` |
| Stale data | `sample stop` then `sample run` with rebuild |
| Port conflict | Change ports in `.env`; update `E2E_*` URLs |
| Passes local, fails Jenkins | Mirror `run-e2e.sh` in `09-e2e-tests.groovy` |
| Timeouts | Increase `playwright.config.ts` timeout; wait for `/health` |
