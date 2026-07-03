# Migrate Jenkins → GitHub Actions (Cursor)

> **Extends:** [05-migrate-jenkins-to-gh-actions.md](../universal/05-migrate-jenkins-to-gh-actions.md)  
> **Skills:** [gh-actions-mapping](../../skills/universal/gh-actions-mapping.md) · [jenkins-stages](../../skills/universal/jenkins-stages.md) · [task-orchestration](../../skills/cursor/task-orchestration.md) · [shell-execution](../../skills/cursor/shell-execution.md)

Cursor-specific workflow for exporting the enterprise Jenkins pipeline to GitHub Actions workflows.

## When to Use This Playbook

- Moving repos to GitHub-native CI
- Hybrid period: GH Actions primary, Jenkins retained for legacy
- Open-source publication requiring Actions badges

## AskQuestion — Project Config

| Question | Migration impact |
|----------|------------------|
| Full migration or hybrid? | Which stages move to GH |
| Target GH workflow structure (mono vs per-env) | `.github/workflows/` layout |
| Enabled stages in `pipeline.config.yml` | Scope of generated YAML |
| Jenkins-only features (shared lib, approvals) | GH environments, reviewers |
| Registry and cloud deploy targets | Actions secrets, `deploy_*` parity |
| Self-hosted Actions runners needed? | `runs-on` labels |

## CreatePlan — Before Implementation

**Always CreatePlan.** Document:

1. Inverse mapping: each enabled `stages.*` → GH job(s)
2. Workflow file split (ci.yml, deploy-staging.yml, deploy-prod.yml)
3. Secrets translation table (Jenkins credential ID → `secrets.*`)
4. Stages with no GH equivalent (e.g., custom Groovy deploy hooks)
5. Decommission steps for Jenkins multibranch job

Get user sign-off before generating workflow files.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Stage exporter | `explore` | One subagent **per enabled pipeline stage** |
| Workflow composer | `generalPurpose` | Generate `.github/workflows/*.yml` |
| Secret mapper | `explore` | `config/.env` → GH secrets checklist |
| Parity tester | `shell` | Local tests mirroring GH jobs |

Spawn **Stage exporter** subagents in parallel — limit to **enabled stages only** (read `pipeline.config.yml` first). Typical set: `build`, `unit_tests`, `security_scan`, `package`, `deploy_*`, `e2e_tests`.

Then **Workflow composer** → **Secret mapper** → **Parity tester**.

## Shell Commands (run via Shell tool)

Baseline before and after migration (run via Shell tool):

```bash
./pipeline.sh validate && ./pipeline.sh pipeline dry-run
./pipeline.sh test unit && ./pipeline.sh test integration && ./pipeline.sh test e2e
./pipeline.sh sample run && ./pipeline.sh test e2e && ./pipeline.sh sample stop
```

## Cursor Execution Flow

1. Read universal playbook and `skills/universal/gh-actions-mapping.md` (reverse direction).
2. **AskQuestion** for migration scope and GH org secrets available.
3. **CreatePlan** with stage→workflow mapping; user approves.
4. Read `config/pipeline.config.yml` — only export `enabled: true` stages.
5. Parallel Task: **Stage exporter** per enabled stage (reads `pipeline/stages/*.groovy`).
6. Generate `.github/workflows/` YAML mirroring stage order in `pipeline/Jenkinsfile`.
7. Produce `docs/gh-secrets-checklist.md` from **Secret mapper** (do not commit values).
8. Shell: run local `test *` commands as parity baseline.
9. Disable Jenkins job in plan; set `stages.*.enabled: false` if fully decommissioning.

## Success Criteria

- GH workflows cover all user-approved enabled stages (see `skills/universal/gh-actions-mapping.md` for stage→action mapping)
- Local `./pipeline.sh test *` results match pre-migration baseline
- Secrets checklist complete; no values in repo; Jenkins decommission timeline documented
- Hybrid mode: `pipeline dry-run` still passes on remaining Jenkins jobs

## Escalation

Reverse migration → [04-migrate-gh-actions-to-jenkins.md](./04-migrate-gh-actions-to-jenkins.md) · Runtime issues → [07-troubleshoot-pipeline.md](./07-troubleshoot-pipeline.md)
