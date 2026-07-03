## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Add a New Pipeline Stage Module

Add a custom stage to the enterprise Jenkins CI/CD framework while preserving the modular pattern in `pipeline/stages/`, config-driven toggles in `config/pipeline.config.yml`, and dynamic loading via `loadStage()` in `pipeline/Jenkinsfile`.

## When to Use

- New capability not covered by the 14 default stages (contract tests, SBOM, load tests)
- Project-specific gate before production deploy
- Inserting optional quality checks between existing stages

## Architecture Recap

```
pipeline/Jenkinsfile              # stage() blocks + isStageEnabled() + loadStage()
pipeline/stages/NN-name.groovy    # return { ... } closures
config/pipeline.config.yml        # stages.<key>.enabled: true|false
```

Existing stages (00–13): checkout → build → unit_tests → code_quality → security_scan → package → deploy_dev → integration → deploy_staging → e2e_tests → dast → deploy_prod → smoke_tests → notify.

## Step-by-Step

### 1. Choose stage key and position

- **Key**: snake_case matching config YAML (e.g. `contract_tests`, `sbom`).
- **Position**: Prefer appending before `notify` (post block) to avoid renumbering all files.

### 2. Create the Groovy module

Create `pipeline/stages/14-contract-tests.groovy` (example):

```groovy
return {
    echo '=== Stage: Contract Tests ==='
    def projectDir = "${WORKSPACE}/sample-project"

    dir(projectDir) {
        sh '''
            if [ -f contracts/pact-verify.sh ]; then
                bash contracts/pact-verify.sh
            else
                echo 'No contract tests configured — skipping'
            fi
        '''
    }
    echo 'Contract tests completed.'
}
```

**Conventions:**

- File prefix `NN-` matches execution order (two digits, zero-padded).
- Always `return { ... }` — Jenkins evaluates and calls `.call()`.
- Use `env.DOCKER_REGISTRY`, `env.PROJECT_NAME`, `env.IMAGE_TAG` for consistency.
- Fail with `error 'message'` for blocking gates; `|| true` only for advisory scans.

### 3. Register in Jenkinsfile

```groovy
stage('Contract Tests') {
    when { expression { isStageEnabled('contract_tests') } }
    steps {
        script { loadStage('14-contract-tests').call() }
    }
}
```

Place before `Deploy Prod` for release gates; after `Integration Tests` for API validation.

### 4. Add config entry

```yaml
  contract_tests:
    enabled: true
    description: Pact contract verification against provider APIs
    tool: pact
```

Set `enabled: false` for projects that do not need it.

### 5. Update validation (if adding 15th+ stage)

`scripts/validate-config.sh` expects 14 stage files. Update the count check when adding stages:

```bash
if [[ "${STAGE_COUNT}" -lt 15 ]]; then
```

### 6. Add CLI support (optional)

Extend `pipeline.sh` for local runs:

```bash
test)
  case "${sub}" in
    contract) bash "${ROOT_DIR}/scripts/run-contract.sh" ;;
```

### 7. Document environment variables

Add new vars to `config/.env.example` with comments.

### 8. Test

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Toggle `contract_tests.enabled: false` — stage should skip via `isStageEnabled`. Trigger Jenkins build to confirm.

## Inserting Between Existing Stages

To run between `04-security-scan` and `05-package`:

1. Rename `05-package.groovy` → `06-package.groovy`, shift all subsequent files +1.
2. Create `05-sbom.groovy` for the new stage.
3. Update every `loadStage('NN-...')` reference in `pipeline/Jenkinsfile`.

**Prefer** adding at end (before notify) to avoid mass renumbering.

## Checklist

- [ ] `pipeline/stages/NN-<name>.groovy` with `return { }` pattern
- [ ] `stage()` in `pipeline/Jenkinsfile` with `when { isStageEnabled }`
- [ ] Config block in `pipeline.config.yml`
- [ ] `.env.example` updated for new secrets/URLs
- [ ] Jenkins credentials for any `withCredentials` usage
- [ ] `validate-config.sh` stage count updated if needed
- [ ] Dry-run and Jenkins test build passed

## Anti-Patterns

- Do not embed large scripts inline — use `scripts/` helpers.
- Do not hardcode paths — use `${WORKSPACE}` and config-driven service lists.
- Do not skip the config toggle — every stage must be disable-able without deleting files.
