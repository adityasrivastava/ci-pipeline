#!/usr/bin/env bash
# Delete a local Jenkins Pipeline job (no Git SCM demo jobs).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
JENKINS_USER="${JENKINS_ADMIN_USER:-admin}"
JENKINS_PASS="${JENKINS_ADMIN_PASSWORD:-changeme}"
JOB_NAME=""
ASSUME_YES=false

log() { echo "[jenkins-remove] $*"; }
fail() { log "ERROR: $*"; exit 1; }

usage() {
  cat <<'EOF'
Delete a local Jenkins Pipeline job (created by ./pipeline.sh jenkins seed).

Usage: ./pipeline.sh jenkins remove <job-name> [options]

Options:
  --yes, -y    Skip confirmation prompt

Examples:
  ./pipeline.sh jenkins remove imported-project
  ./pipeline.sh jenkins remove demo-project --yes
EOF
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --yes|-y) ASSUME_YES=true ;;
    -h|--help) usage ;;
    -*)
      fail "Unknown option: $1"
      ;;
    *)
      [[ -z "${JOB_NAME}" ]] || fail "Unexpected extra argument: $1"
      JOB_NAME="$1"
      ;;
  esac
  shift
done

[[ -n "${JOB_NAME}" ]] || JOB_NAME="${PROJECT_NAME:-demo-project}"

wait_for_jenkins() {
  for _ in $(seq 1 30); do
    if curl -sf "${JENKINS_URL}/login" >/dev/null 2>&1; then
      return 0
    fi
    sleep 2
  done
  fail "Jenkins not reachable at ${JENKINS_URL}. Run: ./pipeline.sh jenkins up"
}

job_exists() {
  curl -sf -o /dev/null -w "%{http_code}" -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/job/${JOB_NAME}/api/json" | grep -q 200
}

delete_job() {
  local cookie_jar crumb http_code
  cookie_jar="$(mktemp)"

  curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/login" >/dev/null

  crumb=$(curl -sf -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/crumbIssuer/api/json" \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['crumb'])")

  http_code=$(curl -s -o /tmp/jenkins-remove-response.txt -w "%{http_code}" \
    -c "${cookie_jar}" -b "${cookie_jar}" \
    -u "${JENKINS_USER}:${JENKINS_PASS}" \
    -H "Jenkins-Crumb:${crumb}" \
    -X POST \
    "${JENKINS_URL}/job/${JOB_NAME}/doDelete")

  rm -f "${cookie_jar}"

  # Jenkins returns 302 on successful delete
  if [[ "${http_code}" != "200" && "${http_code}" != "302" ]]; then
    [[ -s /tmp/jenkins-remove-response.txt ]] && cat /tmp/jenkins-remove-response.txt
    fail "Delete failed with HTTP ${http_code}"
  fi
}

wait_for_jenkins

if ! job_exists; then
  log "Job not found (already removed): ${JENKINS_URL}/job/${JOB_NAME}/"
  exit 0
fi

if [[ "${ASSUME_YES}" != true ]]; then
  echo "Delete Jenkins job '${JOB_NAME}' at ${JENKINS_URL}? [y/N]"
  read -r reply
  case "${reply}" in
    y|Y|yes|YES) ;;
    *) log "Cancelled."; exit 0 ;;
  esac
fi

log "Deleting job: ${JOB_NAME}"
delete_job

if job_exists; then
  fail "Job still exists after delete: ${JENKINS_URL}/job/${JOB_NAME}/"
fi

log "Removed: ${JENKINS_URL}/job/${JOB_NAME}/"
log "Re-create with: ./pipeline.sh jenkins seed ${JOB_NAME}"
