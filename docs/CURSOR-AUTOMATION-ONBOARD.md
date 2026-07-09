# Cursor Automation — Pipeline Onboarding

Hands-off re-validation when `config/` or `projects/**` changes. Create this automation in the Cursor Automations editor (Agents Window → use the `automate` skill).

## Automation design

| Field | Value |
|-------|-------|
| **Name** | Re-validate and seed Jenkins pipeline |
| **Trigger** | Git push to `main` when `config/` or `projects/**` changes — or manual trigger |
| **Tools** | Shell (repo commands) |

## Instructions (prompt)

```
You are onboarding a project inside the ci-pipeline framework repo.

1. Read skills/cursor/SKILL-onboard-project.md and playbooks/cursor/02-onboard-new-project.md.
2. Read config/pipeline.config.yml — identify project.root and enabled stages.
3. Verify the project folder under projects/<name>/ exists and has Dockerfiles for stages.build.services.
4. Run: ./pipeline.sh validate && ./pipeline.sh pipeline dry-run
5. If validation passes, run: ./pipeline.sh jenkins seed <project.name>
6. Report: enabled stages, Jenkins job URL, any failures with fix suggestions.
7. Do NOT commit secrets. Do NOT disable stages without explicit user instruction.
```

## When to trigger

- **Git push** — after changing `config/pipeline.config.yml`, `.env`, or files under `projects/`
- **Manual** — after dropping a new folder under `projects/` without opening Agent chat

## What the automation should NOT do

- Guess project metadata (config must already be set)
- Enable `deploy_prod` without `require_approval: true`
- Commit `.env` secrets

## Related

- Skill: [skills/cursor/SKILL-onboard-project.md](../skills/cursor/SKILL-onboard-project.md)
- CLI: `./pipeline.sh onboard <name> [--seed] [--build]`
- Playbook: [playbooks/cursor/02-onboard-new-project.md](../playbooks/cursor/02-onboard-new-project.md)
