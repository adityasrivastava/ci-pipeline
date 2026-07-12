# Remove Jenkins Job

Delete a local Jenkins Pipeline job (does **not** delete `projects/<name>/` or config).

## Instructions

Follow these skills:

- @.cursor/skills/remove-jenkins-job/SKILL.md
- @skills/cursor/SKILL-remove-jenkins-job.md

## Step 1 — Confirm (AskQuestion)

1. **Job name** — defaults to `project.name` in `pipeline.config.yml`
2. **Skip confirmation?** — `--yes` for automation
3. **Stop deployed app?** — optional `docker compose down` in project folder

## Step 2 — Execute

```bash
./pipeline.sh jenkins remove <name>
./pipeline.sh jenkins remove <name> --yes
```

## Step 3 — Verify

```bash
curl -sf -o /dev/null -w "%{http_code}\n" http://localhost:8080/job/<name>/   # expect 404
```

## Re-seed

```bash
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```
