# Reset Local Pipeline (Start From Scratch)

Alias for `/clean-teardown` — tear down Docker stacks, wipe volumes, and optionally bootstrap fresh Jenkins.

## Instructions

Follow these skills exactly:

- @.cursor/skills/clean-teardown/SKILL.md
- @skills/cursor/SKILL-clean-teardown.md

## Step 1 — Confirm (AskQuestion)

Ask before running anything destructive:

1. **Teardown only** (`./pipeline.sh clean`) or **full reset** (`./pipeline.sh reset`)?
2. **Reset `config/.env`** to defaults? (`--reset-env` — backs up existing file)

Default: `./pipeline.sh reset` (keeps `.env`, fresh Jenkins + seeded demo job).

## Step 2 — Execute

Run from repo root with Shell (`required_permissions: ["all"]`):

```bash
./pipeline.sh reset
# or
./pipeline.sh reset --reset-env
# or teardown only:
./pipeline.sh clean
```

## Step 3 — Verify

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Re-seed onboarded jobs if Jenkins was wiped:

```bash
./pipeline.sh jenkins seed <name>
```

## Rules

- Confirm before `--reset-env`
- Never delete `projects/<name>/` source unless explicitly asked
- Do not run on shared/existing Jenkins without approval

## Output

Report: command run, volumes cleared, `.env` reset (yes/no), Jenkins URL, suggested next step.
