#!/usr/bin/env bash
# End-to-end demo of the Enterprise CI/CD pipeline framework.
# Runs validation, pipeline dry-run, tests, and (when Docker is available)
# the sample polyglot stack.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"
PIPELINE="${ROOT_DIR}/pipeline.sh"

WITH_JENKINS=false
WITH_E2E=false
QUICK_ONLY=false
SKIP_SAMPLE=false

usage() {
  cat <<'EOF'
Enterprise CI/CD Pipeline — interactive demo

Usage: ./scripts/run-demo.sh [options]

Options:
  --quick          Offline only: validate, dry-run, unit tests (no Docker)
  --with-jenkins   Start Jenkins if not already running (requires Docker)
  --with-e2e       Run Playwright E2E tests (implies sample stack)
  --skip-sample    Skip starting the sample Docker stack
  -h, --help       Show this help

Examples:
  ./scripts/run-demo.sh                    # Standard demo (tests + sample stack)
  ./scripts/run-demo.sh --quick            # Fast demo without Docker
  ./scripts/run-demo.sh --with-jenkins     # Full demo including Jenkins UI
  ./scripts/run-demo.sh --with-e2e         # Include browser E2E tests

Equivalent: ./pipeline.sh demo [options]
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --quick)        QUICK_ONLY=true; shift ;;
    --with-jenkins) WITH_JENKINS=true; shift ;;
    --with-e2e)     WITH_E2E=true; shift ;;
    --skip-sample)  SKIP_SAMPLE=true; shift ;;
    -h|--help)      usage; exit 0 ;;
    *)              echo "[demo] Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

STEP=0
TOTAL_STEPS=4
$QUICK_ONLY && TOTAL_STEPS=3
$WITH_JENKINS && TOTAL_STEPS=$((TOTAL_STEPS + 1))
[[ "${SKIP_SAMPLE}" == "false" && "${QUICK_ONLY}" == "false" ]] && TOTAL_STEPS=$((TOTAL_STEPS + 1))
$WITH_E2E && TOTAL_STEPS=$((TOTAL_STEPS + 1))

banner() {
  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Enterprise CI/CD Pipeline — Demo"
  echo "══════════════════════════════════════════════════════════════"
  echo ""
}

step() {
  STEP=$((STEP + 1))
  echo ""
  echo "── Step ${STEP}/${TOTAL_STEPS}: $* ──"
  echo ""
}

has_compose() {
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    return 0
  fi
  if command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
    return 0
  fi
  return 1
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
  echo "[demo] ERROR: ${label} did not become ready at ${url}" >&2
  return 1
}

summary() {
  local jenkins_port="${JENKINS_PORT:-8080}"
  local ui_port="${UI_PORT:-4200}"
  local users_port="${API_USERS_PORT:-8001}"
  local products_port="${API_PRODUCTS_PORT:-8002}"

  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Demo complete"
  echo "══════════════════════════════════════════════════════════════"
  echo ""
  echo "  Pipeline stages : config/pipeline.config.yml (14 modular stages)"
  echo "  Jenkinsfile     : pipeline/Jenkinsfile"
  echo ""
  if jenkins_ready 2>/dev/null; then
    echo "  Jenkins UI        http://localhost:${jenkins_port}"
    echo "  Login             ${JENKINS_ADMIN_USER:-admin} / (see config/.env)"
    echo ""
  fi
  if [[ "${SKIP_SAMPLE}" == "false" && "${QUICK_ONLY}" == "false" ]] && has_compose; then
    echo "  Sample UI         http://localhost:${ui_port}"
    echo "  Users API         http://localhost:${users_port}/api/users"
    echo "  Products API      http://localhost:${products_port}/api/products"
    echo ""
  fi
  echo "  Useful commands:"
  echo "    ./pipeline.sh validate"
  echo "    ./pipeline.sh pipeline dry-run"
  echo "    ./pipeline.sh test unit|integration|e2e"
  echo "    ./pipeline.sh sample run|stop"
  echo "    ./pipeline.sh jenkins up|down|logs"
  echo ""
}

banner

step "Validate configuration and pipeline structure"
"${PIPELINE}" validate
"${PIPELINE}" pipeline dry-run

step "Run unit tests (pytest — mirrors unit_tests stage)"
"${PIPELINE}" test unit

if [[ "${QUICK_ONLY}" == "true" ]]; then
  summary
  exit 0
fi

has_compose || {
  echo "[demo] Docker/Podman not found — skipping sample stack and Jenkins."
  echo "[demo] Re-run with Docker running for the full experience."
  summary
  exit 0
}

if [[ "${WITH_JENKINS}" == "true" ]]; then
  step "Start Jenkins (mirrors CI controller setup)"
  if jenkins_ready; then
    echo "[demo] Jenkins already running at http://localhost:${JENKINS_PORT:-8080}"
  else
    "${PIPELINE}" jenkins up
    wait_for_url "http://localhost:${JENKINS_PORT:-8080}/login" "Jenkins"
  fi
fi

if [[ "${SKIP_SAMPLE}" == "false" ]]; then
  step "Start sample project (Angular UI + 2 FastAPI services)"
  "${PIPELINE}" sample run
  wait_for_url "http://localhost:${API_USERS_PORT:-8001}/health" "Users API"
  wait_for_url "http://localhost:${API_PRODUCTS_PORT:-8002}/health" "Products API"
  wait_for_url "http://localhost:${UI_PORT:-4200}" "Angular UI" 45

  step "Run integration tests (mirrors integration stage)"
  "${PIPELINE}" test integration
fi

if [[ "${WITH_E2E}" == "true" ]]; then
  step "Run E2E tests (Playwright — mirrors e2e_tests stage)"
  "${PIPELINE}" test e2e
fi

summary
