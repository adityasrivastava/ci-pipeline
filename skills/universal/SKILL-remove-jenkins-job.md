## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Remove a Jenkins Job

Delete a local Jenkins Pipeline job created by `./pipeline.sh jenkins seed` or `./pipeline.sh onboard <name> --seed`. This removes the **Jenkins job only** — it does not delete project code under `projects/<name>/` or change `pipeline.config.yml`.

## When to Use

- Offboarding a project from local Jenkins
- Cleaning up duplicate or test jobs before re-seeding
- Resetting Jenkins jobs without wiping all Jenkins data (`jenkins clean` removes everything)

## What This Does NOT Do

| Action | Command |
|--------|---------|
| Delete `projects/<name>/` code | Manual / git |
| Unset `project.root` in config | Edit `pipeline.config.yml` or re-onboard another project |
| Stop Jenkins or wipe volumes | `./pipeline.sh jenkins down` or `jenkins clean` |
| Remove pipeline stages | [SKILL-remove-stage.md](SKILL-remove-stage.md) |

## CLI

```bash
# Delete a named job (prompts for confirmation)
./pipeline.sh jenkins remove imported-project

# Non-interactive (CI / automation)
./pipeline.sh jenkins remove demo-project --yes

# Defaults to PROJECT_NAME from config/.env when name omitted
./pipeline.sh jenkins remove
```

## Workflow

1. Confirm Jenkins is running: `curl -sf http://localhost:8080/login`
2. Identify job name — matches `project.name` in `pipeline.config.yml` (e.g. `imported-project`)
3. Run `./pipeline.sh jenkins remove <name>`
4. Optional: stop deployed app compose stack for that project from `projects/<name>/`

## Re-create a Job

```bash
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

## Checklist

```
- [ ] Job name confirmed (not deleting wrong project)
- [ ] User aware project folder and config are kept
- [ ] ./pipeline.sh jenkins remove <name> succeeded
- [ ] Job URL returns 404: http://localhost:8080/job/<name>/
```

## Related

- Seed job: `./pipeline.sh jenkins seed` — [SKILL-onboard-project.md](SKILL-onboard-project.md)
- Full Jenkins reset: [SKILL-clean-teardown.md](SKILL-clean-teardown.md)
