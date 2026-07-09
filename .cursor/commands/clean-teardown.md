# Clean and Teardown (Start From Scratch)

Stop all local pipeline infrastructure, remove Docker volumes, clear artifacts, and optionally bootstrap a fresh Jenkins stack.

## Instructions

Follow these skills and playbooks exactly:

- @.cursor/skills/clean-teardown/SKILL.md
- @skills/cursor/SKILL-clean-teardown.md
- @playbooks/cursor/01-first-time-setup.md (when re-running setup)

## Step 1 — Confirm scope (AskQuestion)

Before running destructive commands, ask:

| Question | Maps to |
|----------|---------|
| Teardown only, or teardown + fresh setup? | `clean` vs `reset` |
| Reset `config/.env` to defaults? | `--reset-env` |
| Keep onboarded `projects/<name>/` folders? | always kept (only containers/volumes removed) |

Default recommendation: **`./pipeline.sh reset`** (teardown + fresh Jenkins). Use `--reset-env` only when env vars are corrupted or unknown.

## Step 2 — Run clean / reset

From repository root via Shell tool (`required_permissions: ["all"]` for Docker):

```bash
# Stop everything, remove volumes, clear reports (Jenkins stays down)
./pipeline.sh clean

# Full scratch: clean + start Jenkins + seed demo job
./pipeline.sh reset

# Also reset config/.env from .env.example (backs up existing)
./pipeline.sh reset --reset-env
```

Equivalent granular commands:

```bash
./pipeline.sh teardown              # apps + Jenkins, removes volumes
./pipeline.sh jenkins clean         # Jenkins only, removes volumes
./pipeline.sh setup                 # after clean, without --reset-env
```

## Step 3 — Validate (after reset)

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

If the user onboarded a project, re-seed if Jenkins data was wiped:

```bash
./pipeline.sh jenkins seed <name>
```

## Rules

- Always confirm before `--reset-env` (overwrites local secrets in `config/.env`)
- Never delete `projects/<name>/` source code unless the user explicitly asks
- Do not run `reset` on a shared/existing Jenkins instance without explicit approval
- `pipeline.config.yml` is preserved unless the user asks to revert it

## Output

When done, report:

1. Which command ran (`clean` or `reset`)
2. Whether volumes and `reports/` were cleared
3. Whether `config/.env` was reset
4. Jenkins URL (if setup ran): `http://localhost:8080`
5. Next step (`./pipeline.sh demo`, `jenkins build`, or `onboard`)
