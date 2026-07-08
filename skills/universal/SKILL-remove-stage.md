## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Remove a Pipeline Stage

Remove or disable a stage from the enterprise Jenkins CI/CD framework while keeping `pipeline/Jenkinsfile`, `pipeline/stages/`, and `config/pipeline.config.yml` consistent.

## When to Use

- Project does not need a capability (DAST, E2E, code quality, deploy prod)
- Removing a custom stage added via [SKILL-add-stage.md](SKILL-add-stage.md)
- Simplifying the pipeline for a smaller project profile

## Soft Remove vs Hard Remove

| Approach | When | Changes |
|----------|------|---------|
| **Soft remove** (preferred) | Built-in stages (00–13) the project skips | Set `enabled: false` in `pipeline.config.yml` only |
| **Hard remove** | Custom stages (14+) or permanently dropping a stage from the framework | Delete `.groovy`, remove Jenkinsfile block, remove config, renumber if needed |

**Default**: use soft remove. Built-in stage files stay in the repo so other projects can re-enable them.

## Architecture Recap

```
pipeline/Jenkinsfile              # stage() blocks + isStageEnabled() + loadStage()
pipeline/stages/NN-name.groovy    # return { ... } closures
config/pipeline.config.yml        # stages.<key>.enabled: true|false
scripts/validate-config.sh        # expects N stage files on disk
```

Default stages (00–13): checkout → build → unit_tests → code_quality → security_scan → package → deploy_dev → integration → deploy_staging → e2e_tests → dast → deploy_prod → smoke_tests → notify.

## Soft Remove (Disable)

Edit `config/pipeline.config.yml`:

```yaml
  dast:
    enabled: false
    description: Dynamic application security testing
```

No other changes. `isStageEnabled('dast')` skips the stage at runtime.

## Hard Remove — Step by Step

### 1. Identify the stage

Map display name → config key → file → Jenkinsfile block:

```bash
ls -1 pipeline/stages/*.groovy | sort
grep -n "isStageEnabled" pipeline/Jenkinsfile
```

| Config key | File | Jenkinsfile |
|------------|------|-------------|
| `checkout` | `00-checkout.groovy` | `stage('Checkout')` |
| `notify` | `13-notify.groovy` | `post { always { ... } }` (not a `stage()`) |

### 2. Check dependencies

Before removing, confirm downstream stages do not assume this stage ran:

| If removing… | Also consider |
|--------------|---------------|
| `deploy_dev` | Disable `integration`, `e2e_tests` |
| `deploy_staging` | Disable `e2e_tests`, `dast` |
| `package` | Disable `deploy_*` stages that pull registry images |
| `build` | Disable `unit_tests`, `security_scan`, `package` |

Warn if removing `checkout` or `build` — most pipelines depend on them.

### 3. Remove config entry

Delete the stage block under `stages:` in `config/pipeline.config.yml` (and `config/pipeline.config.full.yml` if present).

For soft-remove-only, skip this step — keep the block with `enabled: false`.

### 4. Delete the Groovy module

```bash
rm pipeline/stages/NN-<name>.groovy
```

### 5. Remove Jenkinsfile registration

Delete the matching `stage('...') { ... }` block, or for `notify`, remove the `loadStage('13-notify')` call inside `post { always { ... } }`.

```groovy
// Remove entire block:
stage('DAST') {
    when { expression { isStageEnabled('dast') } }
    steps {
        script { loadStage('10-dast').call() }
    }
}
```

### 6. Clean up related files

| Artifact | Action |
|----------|--------|
| `config/.env.example` | Remove env vars only used by this stage (e.g. `ZAP_*`, `SONAR_*`, `E2E_*`) |
| `config/.env` | Remove same vars if present (do not commit secrets) |
| `pipeline.sh` | Remove stage-specific `test` subcommands (e.g. `test e2e`) |
| `scripts/run-*.sh` | Delete helper scripts owned solely by this stage |
| Docs / playbooks | Update references if the stage is documented as required |

### 7. Renumber remaining stages (if removing from the middle)

Only required when a gap in `NN-` prefixes would break ordering expectations or `loadStage()` references.

Example: remove `10-dast.groovy` from the default 14:

1. Rename `11-deploy-prod.groovy` → `10-deploy-prod.groovy`, shift `12` → `11`, `13` → `12`.
2. Update every `loadStage('NN-...')` in `pipeline/Jenkinsfile`.

**Prefer** removing custom stages appended at the end (14+) to avoid mass renumbering.

### 8. Update validation

`scripts/validate-config.sh` checks the stage file count:

```bash
STAGE_COUNT=$(find "${ROOT_DIR}/pipeline/stages" -name "*.groovy" | wc -l)
if [[ "${STAGE_COUNT}" -lt 14 ]]; then   # decrement when hard-removing built-in stages
```

Adjust the expected count when the framework permanently has fewer stage files.

### 9. Validate

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Run stage-specific local tests only for stages that remain and changed neighbors.

## Removing a Custom Stage (14+)

Custom stages added after the default 14 are the best candidates for hard remove:

1. Delete `pipeline/stages/14-<name>.groovy`
2. Remove `stage()` block from `pipeline/Jenkinsfile`
3. Remove `stages.<key>:` from `pipeline.config.yml`
4. Decrement expected count in `scripts/validate-config.sh`
5. Remove any `pipeline.sh` / `scripts/` helpers added with the stage

No renumbering of built-in 00–13 unless you inserted a stage in the middle.

## Checklist

- [ ] Confirmed soft vs hard remove with user
- [ ] Dependency impact reviewed (deploy/test chain)
- [ ] `pipeline.config.yml` updated (disabled or entry removed)
- [ ] `pipeline/stages/NN-*.groovy` deleted (hard remove only)
- [ ] `pipeline/Jenkinsfile` block removed
- [ ] `config/.env.example` cleaned up
- [ ] `scripts/validate-config.sh` stage count updated (hard remove)
- [ ] Remaining stages renumbered if needed
- [ ] `./pipeline.sh validate` and `pipeline dry-run` passed

## Anti-Patterns

- Do not hard-delete built-in stages when `enabled: false` is enough for one project.
- Do not leave orphaned `loadStage('NN-name')` calls — Jenkins will fail at runtime.
- Do not remove `checkout` without an alternative SCM step.
- Do not delete stage files without updating `validate-config.sh` — validation will fail.
- Do not remove env vars still referenced by other stages.

## Rollback

1. Restore deleted files from git: `git checkout -- pipeline/stages/ pipeline/Jenkinsfile config/`
2. Re-add config block with `enabled: true`
3. Re-run `./pipeline.sh validate`
