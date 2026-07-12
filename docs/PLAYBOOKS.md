# Playbooks Index

End-to-end workflows that combine skills (AI instructions) and commands (`./pipeline.sh`).

System context: [ARCHITECTURE.md](ARCHITECTURE.md).

## Which playbook to use?

| I want to... | Playbook |
|--------------|----------|
| Set up for the first time | [01-first-time-setup](../playbooks/universal/01-first-time-setup.md) |
| Apply framework to my project | [02-onboard-new-project](../playbooks/universal/02-onboard-new-project.md) |
| Add or enable a pipeline stage | [03-add-pipeline-stage](../playbooks/universal/03-add-pipeline-stage.md) |
| Migrate GitHub Actions → Jenkins | [04-migrate-gh-actions-to-jenkins](../playbooks/universal/04-migrate-gh-actions-to-jenkins.md) |
| Migrate Jenkins → GitHub Actions | [05-migrate-jenkins-to-gh-actions](../playbooks/universal/05-migrate-jenkins-to-gh-actions.md) |
| Run Playwright E2E tests | [06-run-sample-e2e](../playbooks/universal/06-run-sample-e2e.md) |
| Fix a failing pipeline | [07-troubleshoot-pipeline](../playbooks/universal/07-troubleshoot-pipeline.md) |

## Universal vs Cursor playbooks

| Format | Location | Best for |
|--------|----------|----------|
| **Universal** | `playbooks/universal/` | Any IDE, manual steps, Copilot, Claude Code |
| **Cursor** | `playbooks/cursor/` | Cursor Agent with Task subagents |

Each Cursor playbook extends its universal counterpart with:
- `AskQuestion` prompts at decision points
- `CreatePlan` before multi-file changes
- `Task` subagent spawn instructions per stage
- `Shell` tool calls for `./pipeline.sh`

## Playbook structure

Every playbook contains:

1. **Prerequisites** — what you need before starting
2. **Questions to answer** — links to relevant skills
3. **Steps** — numbered sequence (AI + commands)
4. **Verification** — how to confirm success
5. **Troubleshooting** — common failures

## Workflow overview

```mermaid
flowchart TB
  subgraph onboarding [Onboarding]
    P1[01 First-time setup]
    P2[02 Onboard project]
  end

  subgraph development [Development]
    P3[03 Add stage]
    P4[04 GH Actions to Jenkins]
    P5[05 Jenkins to GH Actions]
  end

  subgraph testing [Testing]
    P6[06 Run E2E]
    P7[07 Troubleshoot]
  end

  P1 --> P2
  P2 --> P3
  P3 --> P6
  P4 --> P6
  P6 --> P7
```

## Related skills

| Playbook | Skills |
|----------|--------|
| 01, 02 | `skills/universal/SKILL-setup-questions.md` |
| 03 | `skills/universal/SKILL-add-stage.md` |
| 04 | `skills/universal/SKILL-gh-actions-to-jenkins.md` |
| 05 | `skills/universal/SKILL-jenkins-to-gh-actions.md` |
| 06 | `skills/universal/SKILL-e2e-playwright.md` |
| 03, 04, 05 | `skills/universal/SKILL-upgrade-stage.md` |
| Security stages | `skills/universal/SKILL-security-scan.md` |

## Cursor users

Start with `playbooks/cursor/01-first-time-setup.md` and reference `.cursor/skills/` for automatic skill discovery in Agent mode.
