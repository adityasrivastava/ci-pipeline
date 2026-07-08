#!/usr/bin/env bash
# Trigger a Jenkins pipeline build and wait for completion.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
JENKINS_USER="${JENKINS_ADMIN_USER:-admin}"
JENKINS_PASS="${JENKINS_ADMIN_PASSWORD:-changeme}"
JOB_NAME="${1:-${PROJECT_NAME:-demo-project}}"
WAIT_TIMEOUT="${JENKINS_BUILD_TIMEOUT:-900}"

log() { echo "[jenkins-build] $*"; }
fail() { log "ERROR: $*"; exit 1; }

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

trigger_build() {
  local cookie_jar crumb http_code
  cookie_jar="$(mktemp)"

  curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/login" >/dev/null

  crumb=$(curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/crumbIssuer/api/json" \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['crumb'])")

  http_code=$(curl -s -o /tmp/jenkins-build-response.txt -w "%{http_code}" \
    -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    -H "Jenkins-Crumb:${crumb}" \
    -X POST \
    "${JENKINS_URL}/job/${JOB_NAME}/build")

  rm -f "${cookie_jar}"

  if [[ "${http_code}" != "201" && "${http_code}" != "200" && "${http_code}" != "302" ]]; then
    [[ -s /tmp/jenkins-build-response.txt ]] && cat /tmp/jenkins-build-response.txt
    fail "Build trigger failed (HTTP ${http_code})"
  fi
}

wait_for_build() {
  local build_url="" building="true" result="" elapsed=0

  log "Waiting for build to start..."
  for _ in $(seq 1 30); do
    build_url=$(curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
      "${JENKINS_URL}/job/${JOB_NAME}/lastBuild/api/json" 2>/dev/null \
      | python3 -c "import json,sys; print(json.load(sys.stdin).get('url',''))" 2>/dev/null || echo "")
    [[ -n "${build_url}" ]] && break
    sleep 2
  done
  [[ -n "${build_url}" ]] || fail "Build did not start within 60s"

  log "Build started: ${build_url}"
  log "Console: ${build_url}console"

  while [[ "${elapsed}" -lt "${WAIT_TIMEOUT}" ]]; do
    read -r building result < <(curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
      "${build_url}api/json" \
      | python3 -c "import json,sys; d=json.load(sys.stdin); print(str(d.get('building',True)).lower(), d.get('result') or '')")

    if [[ "${building}" == "false" ]]; then
      if [[ "${result}" == "SUCCESS" ]]; then
        log "Build succeeded"
        return 0
      fi
      fail "Build ${result:-FAILED}. See ${build_url}console"
    fi

    sleep 5
    elapsed=$((elapsed + 5))
    printf "\r[jenkins-build] Building... (%ds)" "${elapsed}"
  done
  echo ""
  fail "Build timed out after ${WAIT_TIMEOUT}s. See ${build_url}console"
}

wait_for_jenkins
job_exists || fail "Job '${JOB_NAME}' not found. Run: ./pipeline.sh jenkins seed"

log "Triggering Jenkins pipeline: ${JOB_NAME}"
trigger_build
wait_for_build

log "Pipeline complete. Open Jenkins: ${JENKINS_URL}/job/${JOB_NAME}/"
