# Start Pipeline (Local Dev)

Start local Jenkins, seed pipeline jobs, and optionally run demo or onboarded app stacks.

## Instructions

Follow these skills and playbooks exactly:

- @.cursor/skills/start-pipeline/SKILL.md
- @skills/cursor/SKILL-start-pipeline.md
- @playbooks/cursor/01-first-time-setup.md

If the user specified a scope after this command (e.g. "jenkins only", "sample stack"), use it. Otherwise ask via **AskQuestion**.

## Step 1 — Confirm scope (AskQuestion)

| Question | Maps to |
|----------|---------|
| First-time clone or restart? | `setup` vs `start` |
| What to start? | `jenkins` / `apps` / `sample` / `all` |
| Seed Jenkins job for active project? | `./pipeline.sh jenkins seed <name>` |
| Trigger a pipeline build after start? | `./pipeline.sh jenkins build <name>` |

Read `config/pipeline.config.yml` for `project.name` when seeding onboarded projects.

**Defaults (recommended after `/clean-teardown`):**

```bash
./pipeline.sh start
./pipeline.sh jenkins seed <project.name>
./pipeline.sh validate
```

**First-time clone:**

```bash
./pipeline.sh setup
./pipeline.sh validate
```

## Step 2 — Run start commands

From repository root via Shell tool (`required_permissions: ["all"]` for Docker):

```bash
# First-time: copy .env, start Jenkins, seed demo job
./pipeline.sh setup

# Restart Jenkins + seed demo job (keeps existing Jenkins data/volumes)
./pipeline.sh start
./pipeline.sh start jenkins      # same as start

# Start demo or onboarded app only (Jenkins must already be running)
./pipeline.sh start apps

# Start full polyglot sample stack (UI + 2 APIs)
./pipeline.sh start sample
./pipeline.sh sample run         # equivalent

# Start demo API stack directly
./pipeline.sh demo run
```

For existing (non-Docker) Jenkins:

```bash
# config/.env: JENKINS_MODE=existing, JENKINS_URL, JENKINS_AGENT_SECRET
./pipeline.sh jenkins existing
./pipeline.sh validate
```

## Step 3 — Validate

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

If setup hangs, tail logs: `./pipeline.sh jenkins logs` (`block_until_ms: 0`).

## Step 4 — Seed and build (optional)

```bash
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

## Rules

- Run `setup` only when `config/.env` is missing or user confirms first-time setup
- Use `start` (not `setup`) when Jenkins volumes should be preserved
- Never commit secrets to `.env`
- Confirm before `jenkins build` if user did not request it

## Output

When done, report:

1. Which commands ran (`setup`, `start`, `sample run`, etc.)
2. Jenkins URL: `http://localhost:${JENKINS_PORT:-8080}`
3. Seeded job URL(s): `http://localhost:8080/job/<name>/`
4. App URLs (if apps started): demo API, sample UI/APIs
5. Validation results
6. Suggested next step (`jenkins build`, `demo`, `test unit`)
