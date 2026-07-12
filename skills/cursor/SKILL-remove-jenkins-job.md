---
name: pipeline-remove-jenkins-job
description: >-
  Delete a local Jenkins Pipeline job created by jenkins seed or onboard --seed.
  Use when offboarding a project from Jenkins, cleaning duplicate jobs, or before
  re-seeding. Does not delete projects/<name>/ or pipeline.config.yml.
---

# Remove Jenkins Job (Cursor)

> **Extends**: [skills/universal/SKILL-remove-jenkins-job.md](../universal/SKILL-remove-jenkins-job.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. AskQuestion

| Question | Purpose |
|----------|---------|
| Job name to remove? | Defaults to `project.name` from `pipeline.config.yml` |
| Also stop deployed app? | Optional `docker compose down` in `projects/<name>/` |
| Confirm delete? | Destructive for Jenkins job history |

Skip questions when user provides the job name explicitly (e.g. `/remove-jenkins-job imported-project`).

### 2. Verify Before Delete

```bash
curl -sf http://localhost:8080/login
curl -sf -u admin:changeme http://localhost:8080/job/<name>/api/json | head
grep '^  name:' config/pipeline.config.yml
```

Warn if deleting the **active** project in `pipeline.config.yml` — job can be re-seeded; config unchanged.

### 3. Shell Execution

```bash
./pipeline.sh jenkins remove <name>        # interactive
./pipeline.sh jenkins remove <name> --yes  # automation
```

Use `required_permissions: ["all"]` when Jenkins runs on localhost.

### 4. Optional — Stop App Stack

```bash
cd projects/<name> && docker compose down 2>/dev/null || podman compose down
```

Only if user requested stopping the deployed dev environment.

### 5. Document

If removing the onboarded project from docs, update `projects/<name>/README.md` — do not delete the folder unless user asks.

## Checklist

```
- [ ] AskQuestion: job name confirmed
- [ ] User warned: projects/<name>/ and config are kept
- [ ] Jenkins reachable
- [ ] ./pipeline.sh jenkins remove <name> succeeded
- [ ] Optional: compose stack stopped
```

## Slash Command

Type `/remove-jenkins-job` in Cursor Agent chat (see `.cursor/commands/remove-jenkins-job.md`).
