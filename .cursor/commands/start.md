# Start Pipeline

Alias for `/start-pipeline` — boot Jenkins and local app stacks.

## Instructions

Follow these skills exactly:

- @.cursor/skills/start-pipeline/SKILL.md
- @skills/cursor/SKILL-start-pipeline.md

## Step 1 — Confirm (AskQuestion)

1. **First-time** (`./pipeline.sh setup`) or **restart** (`./pipeline.sh start`)?
2. **Jenkins only**, **apps only**, or **both**?
3. **Seed** and/or **build** the active project from `pipeline.config.yml`?

Default: `./pipeline.sh start` + seed active project + validate.

## Step 2 — Execute

Run from repo root with Shell (`required_permissions: ["all"]`):

```bash
./pipeline.sh setup    # first-time
./pipeline.sh start    # restart Jenkins + seed demo job
./pipeline.sh start apps
./pipeline.sh start sample
```

## Step 3 — Verify

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
curl -sf http://localhost:8080/login
```

## Output

Report Jenkins URL, job URLs, app URLs, validation status, and next steps.
