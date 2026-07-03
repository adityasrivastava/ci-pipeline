## AI Assistant Instruction
Compatible with: Cursor, VS Code + GitHub Copilot, Claude Code, ChatGPT
Usage: paste this file into your AI chat, or reference with @file / #file

# Skill: Configure Security Scanning Stage

Configure Semgrep (SAST), OWASP Dependency-Check (SCA), Trivy (container), and OWASP ZAP (DAST). Primary files: `pipeline/stages/04-security-scan.groovy`, `pipeline/stages/10-dast.groovy`, `config/pipeline.config.yml`, `config/.env`.

## When to Use

- Onboarding a project with compliance requirements
- Enabling or tightening security gates before production
- Separating advisory scans from blocking failures

## Stage Overview

| Tool | Type | Stage file | Config key |
|------|------|------------|------------|
| Semgrep | SAST | `04-security-scan.groovy` | `security_scan.tools.sast` |
| OWASP Dependency-Check | SCA | `04-security-scan.groovy` | `security_scan.tools.sca` |
| Trivy | Container CVE | `04-security-scan.groovy` | `security_scan.tools.container` |
| OWASP ZAP | DAST | `10-dast.groovy` | `dast.tool: owasp-zap` |

`03-code-quality.groovy` also runs Semgrep for lint feedback; `04-security-scan` focuses on gate-ready scanning.

## 1. Enable in pipeline config

```yaml
  security_scan:
    enabled: true
    tools:
      sast: semgrep
      sca: owasp-dependency-check
      container: trivy
    fail_on_severity: HIGH

  dast:
    enabled: false   # true for regulated / internet-facing apps
    tool: owasp-zap
```

## 2. Environment variables (`config/.env`)

```bash
TRIVY_SEVERITY=HIGH,CRITICAL
SEMGREP_RULES=p/security-audit
OWASP_DEPENDENCY_CHECK_ENABLED=true
STAGING_URL=https://staging.example.com   # required for DAST
```

Run `./pipeline.sh setup` to copy from `config/.env.example`.

## 3. Semgrep (SAST)

```bash
semgrep scan --config p/security-audit sample-project/
```

Docker fallback:

```bash
docker run --rm -v $PWD:/src returntocorp/semgrep \
  semgrep scan --config p/security-audit /src/sample-project/
```

| Setting | Purpose |
|---------|---------|
| `SEMGREP_RULES` | `p/default`, `p/security-audit`, or custom `.semgrep.yml` |
| `--json -o report.json` | Machine-readable Jenkins artifacts |
| `|| true` | Start advisory; remove when gate-ready |

## 4. OWASP Dependency-Check (SCA)

Scans `requirements.txt`, `package.json`, `pom.xml`.

```bash
docker run --rm \
  -v ${WORKSPACE}:/src \
  -v dependency-check-data:/usr/share/dependency-check/data \
  owasp/dependency-check:latest \
  --scan /src/sample-project --format JSON --out /src/reports/dependency-check
```

Setup:

1. Set `OWASP_DEPENDENCY_CHECK_ENABLED=true`.
2. Mount NVD data volume on agent (first run downloads CVE DB — 10–20 min).
3. Add `config/dependency-check-suppressions.xml` for accepted findings.
4. Wire into `04-security-scan.groovy` after Trivy/Semgrep.

## 5. Trivy (container scanning)

Scans images from `01-build.groovy`: `{DOCKER_REGISTRY}/{PROJECT_NAME}-{service}:{IMAGE_TAG}`.

| Variable | Default | Description |
|----------|---------|-------------|
| `TRIVY_SEVERITY` | `HIGH,CRITICAL` | Report filter |
| `TRIVY_FAIL_ON_FINDINGS` | `false` | `true` to fail build |

```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 \
  ghcr.io/myorg/sample-project-api-users:42
```

Services in sample project: `api-users`, `api-products`, `ui`.

## 6. OWASP ZAP (DAST)

Runs after `08-deploy-staging` in `10-dast.groovy`:

```bash
docker run --rm --network host \
  -v ${WORKSPACE}/reports:/zap/wrk:rw \
  ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
  -t ${STAGING_URL} -r dast-report.html -I
```

Enable: `dast.enabled: true`, set `STAGING_URL`, deploy staging first. For auth targets use `zap-full-scan.py` with Jenkins-stored context.

## 7. Failure policy matrix

| Maturity | Semgrep | Dependency-Check | Trivy | ZAP |
|----------|---------|------------------|-------|-----|
| Initial | advisory | advisory | advisory | disabled |
| Team ready | fail HIGH | fail CVSS ≥ 7 | exit-code 1 on HIGH | baseline advisory |
| Regulated | fail + block | suppressions file | fail CRITICAL | enabled + gate |

Align with `security_scan.fail_on_severity` in config.

## 8. Validate and archive

```bash
./pipeline.sh validate && ./pipeline.sh sample run
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image sample-project-ui:latest
```

Archive reports:

```groovy
archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Trivy image not found | Run build stage first; verify image tag |
| Semgrep timeout | Reduce scope with `--include` paths |
| Dependency-Check OOM | Increase agent memory; scan per-service |
| ZAP cannot reach target | Check `network host`, firewall, `STAGING_URL` |
