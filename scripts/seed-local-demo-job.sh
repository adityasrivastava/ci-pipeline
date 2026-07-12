#!/usr/bin/env bash
# Create a Jenkins Pipeline job for local demo — no Git SCM required.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"
PIPELINE_SRC="${ROOT_DIR}/pipeline/Jenkinsfile.local"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
JENKINS_USER="${JENKINS_ADMIN_USER:-admin}"
JENKINS_PASS="${JENKINS_ADMIN_PASSWORD:-changeme}"
JOB_NAME="${1:-demo-project}"

log() { echo "[seed-local] $*"; }
fail() { log "ERROR: $*"; exit 1; }

[[ -f "${PIPELINE_SRC}" ]] || fail "Missing ${PIPELINE_SRC}"

wait_for_jenkins() {
  for _ in $(seq 1 60); do
    if curl -sf "${JENKINS_URL}/login" >/dev/null 2>&1; then
      return 0
    fi
    sleep 2
  done
  fail "Jenkins not reachable at ${JENKINS_URL}. Run: ./pipeline.sh jenkins up"
}

get_crumb() {
  curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/crumbIssuer/api/json" \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['crumb'])"
}

job_exists() {
  curl -sf -o /dev/null -w "%{http_code}" -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/job/${JOB_NAME}/api/json" | grep -q 200
}

write_job_config() {
  local out="$1"
  PIPELINE_SRC="${PIPELINE_SRC}" python3 <<'PY' > "${out}"
import os
import xml.sax.saxutils as xml

src = os.environ["PIPELINE_SRC"]
script = open(src, encoding="utf-8").read()
script = script.replace("]]>", "]]]]><![CDATA[>")

print("""<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job">
  <description>Local demo pipeline — no Git required. Files mounted at /workspace/ci-pipeline</description>
  <keepDependencies>false</keepDependencies>
  <properties/>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition" plugin="workflow-cps">
    <script><![CDATA[""" + script + """]]></script>
    <sandbox>false</sandbox>
  </definition>
  <triggers/>
  <disabled>false</disabled>
</flow-definition>""")
PY
}

apply_job_config() {
  local config_file cookie_jar crumb http_code url action
  config_file="$(mktemp)"
  cookie_jar="$(mktemp)"
  write_job_config "${config_file}"

  curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/login" >/dev/null

  crumb=$(curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/crumbIssuer/api/json" \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['crumb'])")

  if job_exists; then
    log "Replacing existing job: ${JOB_NAME}"
    http_code=$(curl -s -o /tmp/jenkins-seed-response.txt -w "%{http_code}" \
      -c "${cookie_jar}" -b "${cookie_jar}" \
      -u "${JENKINS_USER}:${JENKINS_PASS}" \
      -H "Jenkins-Crumb:${crumb}" \
      -X POST \
      "${JENKINS_URL}/job/${JOB_NAME}/doDelete")
    log "Delete response: HTTP ${http_code}"
    sleep 1
  fi

  log "Creating job: ${JOB_NAME}"
  url="${JENKINS_URL}/createItem?name=${JOB_NAME}"
  action="create"

  http_code=$(curl -s -o /tmp/jenkins-seed-response.txt -w "%{http_code}" \
    -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    -H "Jenkins-Crumb:${crumb}" \
    -X POST \
    --data-binary @"${config_file}" \
    -H "Content-Type: application/xml" \
    "${url}")

  rm -f "${config_file}" "${cookie_jar}"

  if [[ "${http_code}" != "200" ]]; then
    log "Jenkins responded with HTTP ${http_code} during ${action}"
    [[ -s /tmp/jenkins-seed-response.txt ]] && cat /tmp/jenkins-seed-response.txt
    fail "Could not ${action} job. Configure manually in the Jenkins UI (see docs/STARTUP-GUIDE.md)."
  fi

  if ! curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/job/${JOB_NAME}/config.xml" | grep -q 'Prepare Local Project'; then
    fail "Job saved but pipeline script missing. Delete the job in Jenkins UI and run: ./pipeline.sh jenkins seed"
  fi
}

wait_for_jenkins
apply_job_config

# shellcheck source=scripts/lib/resolve-project-config.sh
source "${ROOT_DIR}/scripts/lib/resolve-project-config.sh"
resolve_project_config "${JOB_NAME}"

log "Local demo job ready (no Git): ${JENKINS_URL}/job/${JOB_NAME}/"
log "Config: ${PROJECT_CONFIG_FILE}"
log "Open the job and click 'Build Now'."
