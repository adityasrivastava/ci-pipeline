---
name: pipeline-e2e-playwright
description: >-
  Configure and run Playwright E2E tests in the e2e_tests Jenkins stage and
  locally via pipeline.sh. Use when setting up browser tests, Playwright config,
  E2E_BASE_URL, or the 09-e2e-tests.groovy stage.
---

# E2E Playwright Stage (Cursor)

> **Extends**: [skills/universal/SKILL-e2e-playwright.md](../universal/SKILL-e2e-playwright.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Read Current State

- `pipeline/stages/09-e2e-tests.groovy`
- `config/pipeline.config.yml` → `stages.e2e_tests`
- `sample-project/ui/e2e/` (or project-specific test directory)
- `scripts/run-e2e.sh`

### 2. AskQuestion

- UI project path (default: `sample-project/ui`)
- Test directory (default: `e2e/`)
- Target URL (`E2E_BASE_URL`) — local, staging, or dynamic post-deploy?
- Browser (`chromium` | `firefox` | `webkit`)
- Run against staging after deploy or standalone?
- JUnit/HTML reporter for Jenkins?

### 3. CreatePlan (required)

**CreatePlan** with:
- Stage file changes (`09-e2e-tests.groovy`)
- Config updates (`browser`, `tool`)
- Playwright config changes if needed
- Env vars for `.env.example`
- Local test procedure

### 4. Task Tool — Focused Subagent

Spawn one **Task** subagent:

**Subagent prompt template:**

```
Configure Playwright E2E for enterprise Jenkins pipeline.

Stage file: pipeline/stages/09-e2e-tests.groovy
Config key: e2e_tests
UI path: <path>
Test dir: <e2e path>
Browser: <browser>
Base URL env: E2E_BASE_URL=<url>

Update stage .groovy, pipeline.config.yml e2e_tests block, and note any
playwright.config.ts changes. Preserve npm ci / playwright install pattern.

Reference scripts/run-e2e.sh for local parity.
```

### 5. Validate via Shell

Always run the local E2E path after changes:

```bash
./pipeline.sh validate
./pipeline.sh sample run          # if testing against local app
./pipeline.sh test e2e
./pipeline.sh pipeline dry-run
./pipeline.sh sample stop         # teardown when done
```

Use **Shell** tool for each command. Investigate failures before reporting success.

## Checklist

```
- [ ] Stage, config, and test dir read
- [ ] AskQuestion: URL, browser, paths confirmed
- [ ] CreatePlan: approved
- [ ] Task: E2E subagent completed
- [ ] 09-e2e-tests.groovy updated
- [ ] ./pipeline.sh test e2e passed
- [ ] ./pipeline.sh pipeline dry-run passed
```
