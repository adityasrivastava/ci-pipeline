# Onboard Jenkins Pipeline Project

Onboard an application into this CI/CD framework under `projects/<name>/`.

## Instructions

Follow these skills and playbooks exactly:

- @.cursor/skills/onboard-project/SKILL.md
- @skills/cursor/SKILL-onboard-project.md
- @playbooks/cursor/02-onboard-new-project.md

If the user provided a project name or path after this command, use it. Otherwise ask via **AskQuestion** before editing files.

## Step 1 — Collect requirements (AskQuestion)

Ask for:

| Question | Config target |
|----------|---------------|
| Project name | `project.name`, `PROJECT_NAME` |
| Start from `projects/_template/` or existing code? | `projects/<name>/` |
| Language | `project.language` |
| Services to build | `stages.build.services` |
| Container registry | `DOCKER_REGISTRY` |
| Project has unit tests? | `project.tests.enabled`, `stages.unit_tests.enabled`, `stages.build.run_tests_in_dockerfile` |
| Day-one stages | default: `build`, `unit_tests`, `deploy_dev` (or `build` + `deploy_dev` if no tests) |
| Seed Jenkins job after validation? | `--seed` / `--build` |

## Step 2 — CreatePlan (required)

Before any file writes, call **CreatePlan** with:

- Project path: `projects/<name>/`
- Stage enable/disable matrix
- Files to create or modify
- Shell commands to run after approval

Wait for user approval before implementing.

## Step 3 — Create project folder

If `projects/<name>/` does not exist:

```bash
cp -r projects/_template projects/<name>
```

Ensure each service in `stages.build.services` has a Dockerfile with a test `RUN` step (language-agnostic).

## Step 4 — Wire configuration

Set in `config/pipeline.config.yml`:

```yaml
project:
  name: <name>
  root: projects/<name>
```

Set in `config/.env`:

```bash
PROJECT_NAME=<name>
PROJECT_ROOT=projects/<name>
```

Or run:

```bash
./pipeline.sh onboard <name>
```

Day-one stage profile (unless user requests otherwise):

- `build` (`run_tests_in_dockerfile: true`), `deploy_dev` → enabled
- `unit_tests` → disabled (tests run in Dockerfile RUN)
- `checkout`, `code_quality`, `security_scan`, `package`, `deploy_prod` → disabled

## Step 5 — Validate

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Fix any errors before continuing.

## Step 6 — Jenkins (if requested)

```bash
./pipeline.sh jenkins seed <name>
./pipeline.sh jenkins build <name>
```

Report the job URL: `http://localhost:8080/job/<name>/`

## Step 7 — Document

Add or update `projects/<name>/README.md` with:

- Enabled stages
- `./pipeline.sh jenkins build <name>` command
- API URL after deploy (if applicable)

## Rules

- Never commit secrets to `.env`
- Do not enable `deploy_prod` without `require_approval: true`
- Do not delete stage files — only toggle `enabled: false`
- Built-in demos (`demo-project/`, `sample-project/`) stay at repo root

## Output

When done, report:

1. Project path (`projects/<name>/`)
2. Enabled stages
3. Validation results
4. Jenkins job URL (if seeded)
5. Any follow-up steps (security scan, E2E, prod deploy)
