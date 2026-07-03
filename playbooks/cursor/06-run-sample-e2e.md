# Run Sample E2E (Cursor)

> **Extends:** [06-run-sample-e2e.md](../universal/06-run-sample-e2e.md)  
> **Skills:** [sample-project](../../skills/universal/sample-project.md) · [e2e-playwright](../../skills/universal/e2e-playwright.md) · [shell-execution](../../skills/cursor/shell-execution.md) · [task-orchestration](../../skills/cursor/task-orchestration.md)

Cursor-specific workflow for running the sample project's end-to-end Playwright suite locally.

## When to Use This Playbook

- Verifying framework install after [first-time setup](./01-first-time-setup.md)
- Demonstrating full stack (UI + APIs) before onboarding a real project
- Debugging E2E failures in `sample-project/ui/e2e/`

## AskQuestion — Project Config

Minimal questions — use defaults unless the user reports port conflicts:

| Question | Default |
|----------|---------|
| Use sample-project stack? | Yes |
| Custom ports? | `UI_PORT=4200`, `API_USERS_PORT=8001`, `API_PRODUCTS_PORT=8002` |
| Headed vs headless Playwright | Headless (script default) |
| Tear down after run? | Yes — `sample stop` |

Skip AskQuestion when the user says "run e2e" with no constraints.

## CreatePlan — Before Implementation

**Skip CreatePlan** for the happy path. Use Plan mode only when:

- E2E fails repeatedly and root cause is unclear
- Custom `E2E_BASE_URL` points to a remote or staging environment
- Modifying Playwright config or adding new spec files

## Task Subagent Strategy

| Subagent | `subagent_type` | When to spawn |
|----------|-----------------|---------------|
| Stack health | `shell` | After `sample run` — curl `/health` endpoints |
| E2E runner | `shell` | Execute `./pipeline.sh test e2e` |
| Failure analyst | `explore` | Only if E2E fails — read Playwright report + logs |

Do **not** spawn one subagent per pipeline stage for E2E; the sample stack is a single deploy unit. On failure, one **Failure analyst** is sufficient.

Run **Stack health** then **E2E runner** sequentially.

## Shell Commands (run via Shell tool)

Full sequence from repo root:

```bash
./pipeline.sh validate                # optional preflight
./pipeline.sh sample run              # start UI + APIs via Docker Compose
./pipeline.sh test e2e                # Playwright via scripts/run-e2e.sh
./pipeline.sh sample stop             # teardown
```

Incremental debugging:

```bash
./pipeline.sh sample run
curl -sf http://localhost:4200/health
curl -sf http://localhost:8001/health
curl -sf http://localhost:8002/health
./pipeline.sh test e2e
```

Monitor long-running sample logs with `block_until_ms: 0` if needed. Makefile shortcuts: `make sample-run`, `make test-e2e`, `make sample-stop`.

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/e2e-playwright.md`.
2. **AskQuestion** only if ports or target URL differ from defaults.
3. Shell: `sample run` — wait for health endpoints (Stack health subagent).
4. Shell: `test e2e` — capture stdout and report path.
5. On failure: spawn **Failure analyst**; check `sample-project/ui/e2e/playwright.config.ts` and `E2E_*` env vars in `config/.env`.
6. Shell: `sample stop` when done.
7. Summarize pass/fail and link to HTML report if generated.

## Environment Variables

From `config/.env`:

- `E2E_BASE_URL` — UI target (default `http://localhost:4200`)
- `E2E_API_USERS_URL` — users API (default `http://localhost:8001`)
- `E2E_API_PRODUCTS_URL` — products API (default `http://localhost:8002`)

Ensure `sample run` completes before E2E; Playwright does not start the stack.

## Success Criteria

- All three `/health` endpoints return 200 before E2E
- `./pipeline.sh test e2e` exits 0
- `sample-project/ui/e2e/tests/app.spec.ts` scenarios pass
- Stack torn down with `sample stop` (unless user requests keep-alive)

## Escalation

- Jenkins pipeline E2E stage fails (not local) → [07-troubleshoot-pipeline.md](./07-troubleshoot-pipeline.md)
- Onboarding real project E2E → [02-onboard-new-project.md](./02-onboard-new-project.md)
