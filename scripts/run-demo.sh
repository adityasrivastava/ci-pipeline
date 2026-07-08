#!/usr/bin/env bash
# Jenkins-centric demo: start Jenkins, seed the demo job, run build → test → deploy pipeline.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"
PIPELINE="${ROOT_DIR}/pipeline.sh"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"

QUICK_ONLY=false
NO_BUILD=false
WITH_E2E=false

usage() {
  cat <<'EOF'
Enterprise CI/CD Pipeline — Jenkins demo

Runs the build → test → deploy pipeline inside Jenkins (not locally).

Usage: ./scripts/run-demo.sh [options]

Options:
  --quick       Offline only: validate, dry-run, unit tests (no Jenkins)
  --no-build    Start Jenkins and seed job only; do not trigger a build
  --with-e2e    After Jenkins pipeline, run Playwright E2E (sample stack)
  -h, --help    Show this help

Examples:
  ./scripts/run-demo.sh              # Full Jenkins demo (recommended)
  ./scripts/run-demo.sh --quick      # Fast validation without containers
  ./scripts/run-demo.sh --no-build     # Open Jenkins UI and click Build Now

Equivalent: ./pipeline.sh demo [options]
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --quick)     QUICK_ONLY=true; shift ;;
    --no-build)  NO_BUILD=true; shift ;;
    --with-e2e)  WITH_E2E=true; shift ;;
    -h|--help)   usage; exit 0 ;;
    *)           echo "[demo] Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

STEP=0
TOTAL_STEPS=5
$QUICK_ONLY && TOTAL_STEPS=3
$NO_BUILD && TOTAL_STEPS=2
$WITH_E2E && TOTAL_STEPS=$((TOTAL_STEPS + 1))

banner() {
  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Enterprise CI/CD Pipeline — Jenkins Demo"
  echo "══════════════════════════════════════════════════════════════"
  echo ""
}

step() {
  STEP=$((STEP + 1))
  echo ""
  echo "── Step ${STEP}/${TOTAL_STEPS}: $* ──"
  echo ""
}

has_runtime() {
  [[ -n "${CONTAINER_RUNTIME:-}" ]]
}

jenkins_ready() {
  curl -sf "http://localhost:${JENKINS_PORT:-8080}/login" >/dev/null 2>&1
}

wait_for_url() {
  local url="$1"
  local label="$2"
  local attempts="${3:-30}"
  for _ in $(seq 1 "${attempts}"); do
    if curl -sf "${url}" >/dev/null 2>&1; then
      echo "[demo] ${label} ready at ${url}"
      return 0
    fi
    sleep 2
  done
  echo "[demo] WARN: ${label} not ready at ${url}" >&2
  return 1
}

summary() {
  local jenkins_port="${JENKINS_PORT:-8080}"
  local job="${PROJECT_NAME:-demo-project}"
  local api_port="${API_PORT:-8090}"

  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Demo complete"
  echo "══════════════════════════════════════════════════════════════"
  echo ""
  echo "  Pipeline (Jenkins)  build → unit tests → deploy dev"
  echo "  Config              config/pipeline.config.yml"
  echo "  Jenkinsfile         pipeline/Jenkinsfile.local"
  echo ""
  if jenkins_ready 2>/dev/null; then
    echo "  Jenkins UI          http://localhost:${jenkins_port}"
    echo "  Demo job            http://localhost:${jenkins_port}/job/${job}/"
    echo "  Login               ${JENKINS_ADMIN_USER:-admin} / (see config/.env)"
    echo ""
  fi
  if [[ "${QUICK_ONLY}" == "false" && "${NO_BUILD}" == "false" ]] && has_runtime; then
    echo "  Deployed API        http://localhost:${api_port}/api/items"
    echo "  Health              http://localhost:${api_port}/health"
    echo ""
  fi
  echo "  Useful commands:"
  echo "    ./pipeline.sh jenkins build     # re-run pipeline in Jenkins"
  echo "    ./pipeline.sh jenkins logs      # tail Jenkins output"
  echo "    ./pipeline.sh demo stop         # stop deployed demo app"
  echo "    ./pipeline.sh teardown          # stop everything"
  echo ""
}

banner

step "Validate configuration and pipeline structure"
"${PIPELINE}" validate
"${PIPELINE}" pipeline dry-run

if [[ "${NO_BUILD}" == "false" ]]; then
  step "Run unit tests locally (sanity check before Jenkins)"
  "${PIPELINE}" test unit
fi

if [[ "${QUICK_ONLY}" == "true" ]]; then
  summary
  exit 0
fi

has_runtime || {
  echo "[demo] Docker/Podman not found — cannot run Jenkins demo."
  echo "[demo] Re-run with a container runtime, or use --quick for offline validation."
  summary
  exit 1
}

step "Start Jenkins and seed demo pipeline job"
if jenkins_ready; then
  echo "[demo] Jenkins already running at http://localhost:${JENKINS_PORT:-8080}"
else
  "${PIPELINE}" jenkins up
  wait_for_url "http://localhost:${JENKINS_PORT:-8080}/login" "Jenkins" 60
fi
"${PIPELINE}" jenkins seed

if [[ "${NO_BUILD}" == "true" ]]; then
  echo ""
  echo "[demo] Jenkins is ready. Open the job and click 'Build Now':"
  echo "  http://localhost:${JENKINS_PORT:-8080}/job/${PROJECT_NAME:-demo-project}/"
  summary
  exit 0
fi

step "Run Jenkins pipeline (build → test → deploy)"
"${PIPELINE}" jenkins build

step "Verify deployed application"
wait_for_url "http://localhost:${API_PORT:-8090}/health" "Demo API" 20 || true
curl -sf "http://localhost:${API_PORT:-8090}/health" | grep -q '"status":"ok"' 2>/dev/null \
  && echo "[demo] Health check passed" \
  || echo "[demo] WARN: API not reachable yet — check Jenkins deploy stage logs"

if [[ "${WITH_E2E}" == "true" ]]; then
  step "Run E2E tests (Playwright — sample stack)"
  "${PIPELINE}" sample run
  "${PIPELINE}" test e2e
fi

summary
