# Add Pipeline Stage (Cursor)

> **Extends:** [03-add-pipeline-stage.md](../universal/03-add-pipeline-stage.md)  
> **Skills:** [jenkins-stages](../../skills/universal/jenkins-stages.md) · [pipeline-config](../../skills/universal/pipeline-config.md) · [task-orchestration](../../skills/cursor/task-orchestration.md) · [shell-execution](../../skills/cursor/shell-execution.md)

Cursor-specific workflow for adding or modifying a stage in the shared Jenkins pipeline.

## When to Use This Playbook

- New quality gate (e.g., contract tests, license scan)
- Extending an existing stage module
- Re-enabling a disabled stage with custom tooling

## AskQuestion — Project Config

| Question | Purpose |
|----------|---------|
| Stage key name (snake_case) | `pipeline.config.yml` `stages.<key>` |
| Insert after which existing stage? | Ordering in `pipeline/Jenkinsfile` |
| Blocking or informational? | `fail_on_*`, `quality_gate` flags |
| Tools and credentials required | New `.env` vars, Jenkins credentials ID |
| Enable for all projects or sample only? | Default `enabled` value |

## CreatePlan — Before Implementation

**Always CreatePlan** before writing Groovy. Plan must include:

1. Stage key and filename (`NN-name.groovy` convention)
2. `when` expression using `isStageEnabled('<key>')`
3. Config schema addition in `pipeline.config.yml`
4. Credential and env var requirements
5. Rollback: set `enabled: false` without deleting the module

Review plan with user when the stage touches deploy or security boundaries.

## Task Subagent Strategy

| Subagent | `subagent_type` | Scope |
|----------|-----------------|-------|
| Stage auditor | `explore` | Read all `pipeline/stages/*.groovy` for patterns |
| Implementer | `generalPurpose` | New stage file + Jenkinsfile + config YAML |
| Dry-run | `shell` | `pipeline dry-run` and `validate` |

Optional fourth subagent (`explore`) per **similar stage** when mimicking behavior — e.g., spawn one for `04-security-scan` and one for `03-code-quality` when adding a combined gate. Do **not** spawn one subagent per unrelated stage.

Run **Stage auditor** first, then **Implementer**, then **Dry-run**.

## Shell Commands (run via Shell tool)

```bash
./pipeline.sh pipeline dry-run   # after Jenkinsfile + stage file changes
./pipeline.sh validate           # after config schema changes
```

If the stage has local test hooks:

```bash
./pipeline.sh test unit          # unit-test stages
./pipeline.sh test integration   # post-deploy stages
./pipeline.sh test e2e           # browser stages
```

## Implementation Checklist

1. Add `stages.<key>` block to `config/pipeline.config.yml` (`enabled: false` initially).
2. Create `pipeline/stages/NN-<name>.groovy` returning a closure (match existing pattern).
3. Register `stage('<Title>')` in `pipeline/Jenkinsfile` with `when { isStageEnabled('<key>') }`.
4. Wire `environment` or `withCredentials` for secrets — never hardcode.
5. Shell: `pipeline dry-run` → enable stage → re-validate.

## Cursor Execution Flow

1. Read `skills/universal/jenkins-stages.md` and universal playbook.
2. **AskQuestion** for stage purpose, ordering, and failure policy.
3. **CreatePlan** with file list and config schema; await approval.
4. Task: **Stage auditor** extracts conventions from nearest neighbor stage.
5. Implement files; keep diff focused to one stage.
6. Task: **Dry-run** via Shell subagent.
7. Set `enabled: true` in config only after dry-run passes.

## Naming Conventions

- Config key: `snake_case` (e.g., `contract_tests`)
- File: `NN-kebab-case.groovy` (e.g., `14-contract-tests.groovy`)
- Jenkins stage label: Title Case (e.g., `Contract Tests`)

## Success Criteria

- `./pipeline.sh pipeline dry-run` passes with stage enabled
- Stage skipped when `enabled: false` without Jenkinsfile errors
- Stage module follows `return { ... }` closure pattern
- Config documents all tool-specific fields

## Escalation

- Pipeline failure in Jenkins → [07-troubleshoot-pipeline.md](./07-troubleshoot-pipeline.md)
