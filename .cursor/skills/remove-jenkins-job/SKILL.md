---
name: remove-jenkins-job
description: >-
  Delete a local Jenkins Pipeline job created by jenkins seed or onboard --seed.
  Use when offboarding a project from Jenkins, removing duplicate jobs, or before
  re-seeding. Does not remove projects/<name>/ or pipeline.config.yml.
---

# Remove Jenkins Job

**Canonical skill**: Read and follow [skills/cursor/SKILL-remove-jenkins-job.md](../../../skills/cursor/SKILL-remove-jenkins-job.md).

This project skill delegates to the Cursor-optimised workflow in `skills/cursor/`, which extends [skills/universal/SKILL-remove-jenkins-job.md](../../../skills/universal/SKILL-remove-jenkins-job.md).

Pair with [onboard-project](../onboard-project/SKILL.md) to re-seed after removal.
