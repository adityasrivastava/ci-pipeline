# 05 — Migrate Jenkins to GitHub Actions

Export Jenkins pipeline behavior to GitHub Actions while keeping `pipeline.sh` for local dev parity.

## Prerequisites

- Stage list from `config/pipeline.config.yml` and `pipeline/stages/`
- GitHub repo with Actions enabled
- Secrets in GitHub Settings → Secrets
- Team agreement on CI ownership

## Questions to answer

| Question | Skill |
|----------|-------|
| Which stages move first? | [migration-phasing](../skills/migration-phasing.md) |
| Monolith vs reusable workflows? | [gha-reusable-workflows](../skills/gha-reusable-workflows.md) |
| Hybrid Jenkins for deploy? | [hybrid-ci](../skills/hybrid-ci.md) |
| Local dev parity? | [pipeline-sh-local](../skills/pipeline-sh-local.md) |

## Steps

```mermaid
flowchart LR
  J[Jenkins stages] --> W[ci.yml]
  W --> L[pipeline.sh test]
  L --> V[Parity check]
```

### 1. Export inventory (manual)

```bash
./pipeline.sh validate
grep -E 'enabled:' config/pipeline.config.yml
```

Document each enabled stage's Groovy `sh` blocks and env vars.

### 2. Create `.github/workflows/ci.yml` (manual)

Jobs mirror stage order: checkout → validate → unit tests → build/push → deploy (with GitHub Environments for prod approval).

```yaml
      - run: ./pipeline.sh validate
      - run: ./pipeline.sh test unit
```

### 3. Map secrets (manual)

`DOCKER_REGISTRY_TOKEN`, `SONAR_TOKEN`, `SLACK_WEBHOOK_URL` → GitHub secrets. Use Environments for `require_approval` parity.

### 4. E2E job (manual)

```yaml
      - run: ./pipeline.sh sample run
      - run: ./pipeline.sh test e2e
      - run: ./pipeline.sh sample stop
```

### 5. Parallel validation

Run Jenkins and GHA on same commit for two weeks; compare digests and test counts.

### 6. Decommission (manual)

```bash
./pipeline.sh jenkins down   # local Docker only
```

Archive job config; update README with GHA badge.

## Verification

- GHA green on `main` and PRs
- `./pipeline.sh test unit` and `test e2e` pass locally
- Prod deploy requires environment approval
- No plaintext secrets in workflow YAML

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| GHA passes, Jenkins failed | Skipped Jenkins stages may now run in GHA |
| Docker push 403 | `permissions: packages: write` + token |
| Playwright flakes | Match `E2E_*` URLs from `.env.example` |
| Slow workflow | Split jobs with `needs:`; cache deps |
| Lost shared lib | Inline or publish composite action |

Keep `pipeline/` until GHA parity is proven.
