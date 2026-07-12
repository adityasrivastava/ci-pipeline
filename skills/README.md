# Enterprise CI/CD Pipeline — AI Skills

Universal skill files for the modular Jenkins CI/CD pipeline framework. Each skill is a self-contained markdown document you can paste into any AI assistant or reference by path.

## Compatible Assistants

Cursor (`@skills/universal/SKILL-*.md`), VS Code + GitHub Copilot (`#file`), Claude Code, ChatGPT.

## Framework Overview

| Component | Path | Purpose |
|-----------|------|---------|
| Pipeline entry | `pipeline/Jenkinsfile` | 14 conditional stages, config loading |
| Stage modules | `pipeline/stages/00-checkout.groovy` … `13-notify.groovy` | One file per stage |
| Configuration | `config/pipeline.config.yml` | Enable/disable stages per project |
| Environment | `config/.env` | Secrets, URLs, tool settings |
| CLI | `./pipeline.sh` | setup, validate, onboard, jenkins, test, dry-run |
| Onboarded apps | `projects/<name>/` | User applications wired via `pipeline.config.yml` |
| Sample app | `sample-project/` | Python FastAPI APIs + Angular UI |

### Default Stage Order

1. Checkout → 2. Build → 3. Unit Tests → 4. Code Quality → 5. Security Scan → 6. Package & Push → 7. Deploy Dev → 8. Integration Tests → 9. Deploy Staging → 10. E2E Tests → 11. DAST → 12. Deploy Prod → 13. Smoke Tests → 14. Notify (post)

## Universal Skills

| Skill | File | Use when |
|-------|------|----------|
| **Onboard project** | [SKILL-onboard-project.md](universal/SKILL-onboard-project.md) | Add app under `projects/<name>/`, wire config, seed Jenkins |
| **Start pipeline** | [SKILL-start-pipeline.md](universal/SKILL-start-pipeline.md) | Start Jenkins, apps, and seed local jobs |
| **Remove Jenkins job** | [SKILL-remove-jenkins-job.md](universal/SKILL-remove-jenkins-job.md) | Delete local Jenkins job; keep `projects/<name>/` |
| **Clean / teardown** | [SKILL-clean-teardown.md](universal/SKILL-clean-teardown.md) | Reset local Docker stacks, volumes, and Jenkins data |
| **Slash command** | `.cursor/commands/onboard-project.md` | Type `/onboard-project` in Cursor Agent chat |
| **Slash command** | `.cursor/commands/start-pipeline.md` | Type `/start-pipeline` in Cursor Agent chat |
| **Slash command** | `.cursor/commands/start.md` | Type `/start` in Cursor Agent chat |
| **Slash command** | `.cursor/commands/clean-teardown.md` | Type `/clean-teardown` in Cursor Agent chat |
| **Slash command** | `.cursor/commands/remove-jenkins-job.md` | Type `/remove-jenkins-job` in Cursor Agent chat |
| **Slash command** | `.cursor/commands/reset.md` | Type `/reset` in Cursor Agent chat |
| Project questionnaire | [SKILL-setup-questions.md](universal/SKILL-setup-questions.md) | Gather requirements before config edits |
| GHA → Jenkins | [SKILL-gh-actions-to-jenkins.md](universal/SKILL-gh-actions-to-jenkins.md) | Migrating GitHub Actions workflows to this framework |
| Jenkins → GHA | [SKILL-jenkins-to-gh-actions.md](universal/SKILL-jenkins-to-gh-actions.md) | Exporting pipeline to GitHub Actions |
| Add stage | [SKILL-add-stage.md](universal/SKILL-add-stage.md) | Creating a new `pipeline/stages/*.groovy` module |
| Remove stage | [SKILL-remove-stage.md](universal/SKILL-remove-stage.md) | Disabling or permanently deleting a pipeline stage |
| Upgrade stage | [SKILL-upgrade-stage.md](universal/SKILL-upgrade-stage.md) | Bumping tool versions or changing stage behavior |
| Security scan | [SKILL-security-scan.md](universal/SKILL-security-scan.md) | Configuring Semgrep, Trivy, Dependency-Check, ZAP |
| Playwright E2E | [SKILL-e2e-playwright.md](universal/SKILL-e2e-playwright.md) | Setting up browser E2E tests in the pipeline |

## Quick Start

```bash
cp -r projects/_template projects/my-app
./pipeline.sh onboard my-app --seed
./pipeline.sh validate
```

## Using Skills with AI

1. Open the relevant `SKILL-*.md` from `skills/universal/`.
2. Paste the full file into your AI chat, or reference it (`@skills/universal/SKILL-add-stage.md`).
3. Provide project context: language, registry, which stages are enabled, Jenkins mode (docker vs existing).
4. Ask the AI to produce concrete file edits against this repository.

Each skill starts with a standard **AI Assistant Instruction** header for cross-tool compatibility.

## Related Paths

- Jenkins Docker setup: `jenkins/docker-compose.yml`, `jenkins/casc/jenkins.yml`
- Validation: `scripts/validate-config.sh`
- E2E runner: `scripts/run-e2e.sh`
- Onboard CLI: `scripts/onboard-project.sh`
- Cursor Automation: `docs/CURSOR-AUTOMATION-ONBOARD.md`
- Sample Jenkinsfile: `sample-project/Jenkinsfile`
