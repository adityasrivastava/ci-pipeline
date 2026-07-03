## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Upgrade an Existing Pipeline Stage

Update tools, versions, or behavior in an existing stage module (`pipeline/stages/NN-*.groovy`) without breaking the modular framework or config contract in `config/pipeline.config.yml`.

## When to Use

- Bumping scanner versions (Trivy, Semgrep, ZAP, Dependency-Check)
- Switching test runners (pytest → uv, Jest → Vitest)
- Changing fail thresholds, Docker base images, or registry push logic
- Adopting new SonarQube / quality gate policies

## Pre-Upgrade Checklist

1. Identify the stage: file `pipeline/stages/NN-<name>.groovy` and config key under `stages.<name>`.
2. Read current behavior — note advisory (`|| true`) vs blocking (`exit-code 1`) scans.
3. Run baseline locally: `./pipeline.sh test unit`, `./pipeline.sh test e2e`, or stage-specific script.
4. Check `config/.env` and Jenkins credentials still valid after tool change.

## Upgrade Workflow

### 1. Pin tool versions explicitly

Replace floating tags with pinned versions in `sh` blocks or Docker images:

| Tool | Current pattern (example) | Upgrade action |
|------|---------------------------|----------------|
| Trivy | `aquasec/trivy` (latest) | `aquasec/trivy:0.58.0` |
| Semgrep | `returntocorp/semgrep` | Pin + update `--config` ruleset |
| ZAP | `ghcr.io/zaproxy/zaproxy:stable` | Pin to specific stable tag |
| Node (E2E) | `npx playwright` | Lock in `package.json` + `package-lock.json` |
| Python | `pip install -r requirements.txt` | Pin in `requirements-dev.txt` |

Document the pin in a comment at the top of the stage file:

```groovy
// Tool versions: trivy 0.58.0, semgrep 1.96.0 — upgraded 2026-06-28
```

### 2. Update config schema (backward compatible)

Add new keys under the existing stage block; keep old keys working with defaults:

```yaml
  security_scan:
    enabled: true
    tools:
      sast: semgrep
      sca: owasp-dependency-check
      container: trivy
    fail_on_severity: HIGH          # existing
    trivy_version: "0.58.0"         # new optional
    semgrep_config: p/security-audit # new optional
```

Stages should read config via `readYaml` when behavior is config-driven, or use env vars from `config/.env` for secrets and overrides.

### 3. Modify the stage Groovy file

**Example: upgrade Trivy in `04-security-scan.groovy`**

```groovy
def trivyImage = env.TRIVY_IMAGE ?: 'aquasec/trivy:0.58.0'
def severity = env.TRIVY_SEVERITY ?: 'HIGH,CRITICAL'
def failOnFindings = env.TRIVY_FAIL_ON_FINDINGS == 'true'

sh """
    docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \\
        ${trivyImage} image --severity ${severity} \\
        --exit-code \${failOnFindings ? 1 : 0} \\
        ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG}
"""
```

Add corresponding entries to `config/.env.example`:

```
TRIVY_IMAGE=aquasec/trivy:0.58.0
TRIVY_FAIL_ON_FINDINGS=false
```

### 4. Update Jenkins agent / Docker image (if needed)

If upgrading requires new system packages (Playwright browsers, Java for Dependency-Check):

- Update `jenkins/Dockerfile` and rebuild: `docker compose build` in `jenkins/`.
- Or run tools via pinned Docker images (preferred — keeps agent slim).

### 5. Update plugins (Jenkins-level)

Scanner Jenkins plugins (if any) live in `jenkins/plugins.txt`. Bump plugin versions and rebuild Jenkins container:

```bash
./pipeline.sh jenkins down
./pipeline.sh jenkins up
```

### 6. Rollout strategy

| Risk | Strategy |
|------|----------|
| New false positives | Start advisory (`exit-code 0`), review reports 1–2 sprints |
| Breaking CLI flags | Test in branch build before merging stage change |
| Dependency-Check DB | Pre-warm NVD cache on agent or use cached volume |

Toggle strict mode via config:

```yaml
security_scan:
  fail_on_severity: CRITICAL   # tighten gradually: HIGH → CRITICAL only
```

### 7. Validate

```bash
./pipeline.sh validate
./pipeline.sh pipeline dry-run
./pipeline.sh test unit                    # if unit_tests stage changed
./pipeline.sh test e2e                     # if 09-e2e-tests changed
```

Run full Jenkins pipeline on a feature branch. Compare report artifacts before/after upgrade.

## Stage-Specific Notes

| Stage | Common upgrades |
|-------|-----------------|
| `02-unit-tests` | pytest plugins, Node test runner, coverage thresholds |
| `03-code-quality` | Semgrep rulesets, SonarQube scanner, quality gate |
| `04-security-scan` | Trivy DB, Semgrep configs, Dependency-Check suppressions |
| `05-package` | cosign signing, multi-arch builds |
| `09-e2e-tests` | Playwright version, browser matrix, retry policy |
| `10-dast` | ZAP scan type (baseline → full), target URL auth |

## Rollback

1. Revert the stage `.groovy` commit.
2. Restore previous Docker image tag in `.env`.
3. Set stricter config back to advisory if new failures block releases.

Keep upgrade commits focused: one stage per PR when possible.

## Deliverables

- Updated `pipeline/stages/NN-*.groovy` with pinned versions
- Config/env documentation for new variables
- Changelog entry: tool versions, behavior change (advisory → blocking), required credential updates
