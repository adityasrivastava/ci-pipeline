# Demo Pipeline Performance

Why the original `sample-project` pipeline was slow, and what changed for demos.

## Summary

| Profile | Project | Typical runtime | Use case |
|---------|---------|-----------------|----------|
| **Demo** (default) | `demo-project` — 1 FastAPI service | **~2–3 min** | Live demos, quick validation |
| **Full** | `sample-project` — 2 APIs + Angular UI | **~15–25 min** | Production-like showcase |

Switch profiles:

```bash
# Fast demo (default)
cp config/pipeline.config.yml config/pipeline.config.yml   # already demo

# Full polyglot stack
cp config/pipeline.config.full.yml config/pipeline.config.yml
# Also update config/.env: PROJECT_NAME=sample-project, PROJECT_ROOT=sample-project
# and uncomment sample port vars (API_USERS_PORT, UI_PORT, etc.)
```

## What caused the delay (sample-project)

The slow runtime came from **stack complexity** and **too many enabled stages**, not from Jenkins itself.

### 1. Polyglot build — ~8–12 min

| Service | Why it's slow |
|---------|---------------|
| **ui** (Angular) | Multi-stage Docker build: `npm install` + `npm run build` on `node:20-alpine`. Often 5–8 min alone. |
| **api-users** | Python image build + pip install (~1 min) |
| **api-products** | Same as api-users (~1 min) |

The **Build** stage builds all 3 images sequentially.

### 2. Unit tests — ~3–5 min

- `pip install` for both Python APIs
- `npm ci` / `npm install` for Angular
- Jest headless Chrome for UI tests

### 3. Code quality — ~3–5 min

- **Semgrep** full-repo scan (or Docker pull of `returntocorp/semgrep`)
- **SonarQube** analysis when configured

### 4. Security scan — ~5–10 min

- **Trivy** container scan on **3 images** (pulls vulnerability DB on first run)
- **Semgrep** security-audit ruleset (second pass)

### 5. Triple deploy rebuild — ~6–12 min

Each deploy stage runs `docker compose up -d --build`, rebuilding the entire stack:

| Stage | Action |
|-------|--------|
| Deploy Dev | Full rebuild + 10s sleep |
| Deploy Staging | Full rebuild again + 10s sleep |
| Deploy Prod | Manual approval wait + full rebuild again |

That's **3 full stack builds** after the initial Build stage already built 3 images.

### 6. E2E tests — ~3–5 min

- `npm install` in UI directory
- `npx playwright install chromium` (browser download ~100 MB)
- Playwright test run

### 7. Integration wait loops — ~0–60s

Polls APIs for up to 30 × 2s while Angular + APIs start.

---

**Rough total: 15–25+ minutes** depending on Docker layer cache and network.

## What the demo profile does differently

### Lighter project (`demo-project/`)

- **1 service**: single FastAPI API (~30s Docker build)
- No Angular, no Node.js, no Playwright
- 2 pytest tests (sub-second)

### Disabled heavy stages

| Stage | Demo | Reason |
|-------|------|--------|
| code_quality | off | Semgrep + SonarQube |
| security_scan | off | Trivy × N images |
| package | off | No registry push needed locally |
| deploy_staging | off | Avoids 2nd full rebuild |
| e2e_tests | off | Playwright + npm |
| deploy_prod | off | Avoids approval wait + 3rd rebuild |

### Enabled stages (fast path)

1. **Build** — 1 small Python image (~30s)
2. **Unit Tests** — pytest, 2 tests (~15s)
3. **Deploy Dev** — 1-service compose up (~30s)
4. **Integration** — 2 curl checks (~5s)
5. **Smoke Tests** — health + items endpoint (~2s)

## Quick commands

```bash
# Fast demo pipeline
./pipeline.sh jenkins up
./pipeline.sh jenkins seed          # creates demo-project job
./pipeline.sh demo run              # start API locally
# Jenkins → Build Now (~2-3 min)

# Offline validation (no Docker)
./pipeline.sh demo --quick

# Full polyglot experience
cp config/pipeline.config.full.yml config/pipeline.config.yml
./pipeline.sh sample run
```

## Re-enabling stages for your project

Edit `config/pipeline.config.yml` and set `enabled: true` per stage as needed. See [STAGES.md](STAGES.md) for stage details.

For regulated/production workloads, enable `security_scan`, `code_quality`, and `deploy_prod` — expect longer runtimes.
