## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Set Up Playwright E2E Tests in Pipeline

Configure Playwright E2E tests for the Angular UI (`sample-project/ui/e2e/`) and wire them into Jenkins stage `09-e2e-tests`, CLI (`./pipeline.sh test e2e`), and `config/pipeline.config.yml`.

## When to Use

- Adding E2E coverage for a new frontend service
- Connecting E2E to staging after `08-deploy-staging`
- Debugging flaky tests in CI vs local dev

## Project Layout

```
sample-project/ui/e2e/playwright.config.ts
sample-project/ui/e2e/tests/app.spec.ts
pipeline/stages/09-e2e-tests.groovy
scripts/run-e2e.sh
config/pipeline.config.yml   # e2e_tests section
config/.env                  # E2E_BASE_URL, API URLs
```

## Step 1: Install Playwright

```bash
cd sample-project/ui
npm install -D @playwright/test
npx playwright install chromium --with-deps
```

Add to `package.json`:

```json
"scripts": { "e2e": "playwright test", "e2e:report": "playwright show-report" }
```

Commit `package-lock.json` for reproducible CI installs.

## Step 2: Configure Playwright

`e2e/playwright.config.ts`:

```typescript
export default defineConfig({
  testDir: './e2e/tests',
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  use: {
    baseURL: process.env.E2E_BASE_URL || 'http://localhost:4200',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
});
```

- `E2E_BASE_URL` — UI under test (local or staging in CI).
- Disable `webServer` in CI — app must be deployed before E2E stage runs.
- Multi-browser: add projects and `npx playwright install --with-deps`; set `e2e_tests.browser` in config.

## Step 3: Write tests

`e2e/tests/app.spec.ts`:

```typescript
import { test, expect } from '@playwright/test';

test('homepage loads', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveTitle(/Sample/);
});

test('API health reachable', async ({ request }) => {
  const users = process.env.E2E_API_USERS_URL || 'http://localhost:8001';
  expect((await request.get(`${users}/health`)).ok()).toBeTruthy();
});
```

Use `data-testid` in Angular components for stable selectors.

## Step 4: Enable pipeline stage

`config/pipeline.config.yml`:

```yaml
  e2e_tests:
    enabled: true
    description: End-to-end browser tests
    tool: playwright
    browser: chromium
```

`config/.env`:

```bash
E2E_BASE_URL=http://localhost:4200
E2E_API_USERS_URL=http://localhost:8001
E2E_API_PRODUCTS_URL=http://localhost:8002
```

For staging CI set `E2E_BASE_URL=https://staging.example.com` in Jenkins job env.

## Step 5: Jenkins stage (`09-e2e-tests.groovy`)

Runs: `npm ci` → `npx playwright install chromium` → `E2E_BASE_URL=... npx playwright test`.

**Pipeline order:** `08-deploy-staging` must complete first so `E2E_BASE_URL` is reachable. Agent needs Node.js or a Node Docker container.

Add artifacts on failure:

```groovy
archiveArtifacts artifacts: 'sample-project/ui/playwright-report/**', allowEmptyArchive: true
```

## Step 6: Local testing

```bash
./pipeline.sh sample run      # docker-compose: api-users, api-products, ui
./pipeline.sh test e2e        # scripts/run-e2e.sh
```

## Step 7: CI hardening

| Concern | Solution |
|---------|----------|
| Flaky tests | `retries: 2`, `trace: 'on-first-retry'` |
| Resource limits | `workers: 1` in CI |
| Slow cold start | Health-check loop in `run-e2e.sh`; increase timeouts |
| Jenkins timeout | Raise stage timeout if tests exceed 60 min pipeline default |

Validate: `./pipeline.sh validate && ./pipeline.sh test e2e && ./pipeline.sh pipeline dry-run`. Trigger Jenkins with `e2e_tests.enabled: true`.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `ERR_CONNECTION_REFUSED` | Deploy staging first; verify `E2E_BASE_URL` |
| Browser not installed | Ensure `playwright install` in stage |
| Pass locally, fail in CI | Align Jenkins env vars with `config/.env` |
| Timeout | Increase wait in `run-e2e.sh` |

## Deliverables

Tests under `e2e/tests/`, `e2e_tests` enabled in config, `E2E_*` in `.env`, green Jenkins build with archived report on failure.
