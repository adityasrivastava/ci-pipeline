---
name: pipeline-security-scan
description: >-
  Configure and harden the security_scan stage (Trivy, Semgrep, OWASP
  Dependency-Check) in the enterprise Jenkins pipeline. Use when setting up
  SAST, SCA, container scanning, or security gate thresholds.
---

# Security Scan Stage (Cursor)

> **Extends**: [skills/universal/SKILL-security-scan.md](../universal/SKILL-security-scan.md)

Read the universal skill first, then follow Cursor-specific orchestration below.

## Cursor Orchestration

### 1. Read Current State

Read before asking questions:
- `pipeline/stages/04-security-scan.groovy`
- `config/pipeline.config.yml` → `stages.security_scan`
- `config/.env.example` for `TRIVY_SEVERITY`, `DOCKER_REGISTRY`

### 2. AskQuestion

- Which scan layers to enable: container (Trivy) | SAST (Semgrep) | SCA (OWASP DC)?
- Fail pipeline on severity (`HIGH`, `CRITICAL`, `MEDIUM`)?
- Services/images to scan (list matching build stage)?
- Additional Semgrep rulesets?
- Gate merge on findings or report-only?

### 3. CreatePlan (required)

**CreatePlan** covering:
- `04-security-scan.groovy` command changes (especially `--exit-code` behavior)
- `pipeline.config.yml` tool and `fail_on_severity` updates
- New env vars for `.env.example`
- Whether stage stays report-only or becomes a hard gate

### 4. Task Tool — Single Focused Subagent

Spawn one **Task** subagent for the security scan stage:

**Subagent prompt template:**

```
Update security scan stage for enterprise Jenkins pipeline.

File: pipeline/stages/04-security-scan.groovy
Config: stages.security_scan in pipeline.config.yml
Requirements: <from AskQuestion>

Services to scan: <list>
Fail on severity: <level>
Tools: sast=<tool>, sca=<tool>, container=<tool>

Preserve return { } closure. Use Trivy docker fallback pattern from current file.
Output updated .groovy, config YAML block, and .env.example additions.
```

### 5. Validate via Shell

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
```

Optional local scan (if tools installed):

```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image --help
```

## Checklist

```
- [ ] Current stage and config read
- [ ] AskQuestion: tools and severity confirmed
- [ ] CreatePlan: approved
- [ ] Task: security scan subagent completed
- [ ] 04-security-scan.groovy updated
- [ ] pipeline.config.yml updated
- [ ] ./pipeline.sh validate && pipeline dry-run passed
```
