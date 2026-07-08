#!/usr/bin/env bash
# Start local pipeline infrastructure (Jenkins, demo/sample apps).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/compose.sh
source "${ROOT_DIR}/scripts/lib/compose.sh"

SCOPE="${1:-all}"
SKIP_SEED=false
SKIP_WAIT=false

usage() {
  cat <<'EOF'
Start local pipeline infrastructure.

Usage: ./scripts/start.sh [scope] [options]

Scopes:
  all       Start Jenkins and seed demo job (default)
  jenkins   Same as all
  apps      Start demo or sample app only (manual — not via Jenkins)

Options:
  --no-seed   Skip seeding the Jenkins demo job
  --no-wait   Skip health-check waits

Examples:
  ./pipeline.sh start
  ./pipeline.sh start jenkins
  ./pipeline.sh start apps
  ./pipeline.sh start sample      # start full polyglot stack instead of demo
EOF
}

for arg in "$@"; do
  case "${arg}" in
    --no-seed) SKIP_SEED=true ;;
    --no-wait) SKIP_WAIT=true ;;
    -h|--help|help)
      usage
      exit 0
      ;;
  esac
done

# Allow "start sample" as shorthand for apps with sample-project
if [[ "${SCOPE}" == "sample" ]]; then
  SCOPE="apps"
  FORCE_SAMPLE=true
else
  FORCE_SAMPLE=false
fi

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[start] ERROR: docker or podman required" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

log() { echo "[start] $*"; }

ensure_env() {
  if [[ ! -f "${ENV_FILE}" ]]; then
    cp "${CONFIG_DIR}/.env.example" "${ENV_FILE}"
    # shellcheck source=/dev/null
    source "${ENV_FILE}"
    log "Created config/.env from .env.example"
  fi
}

wait_for_url() {
  local url="$1"
  local label="$2"
  local attempts="${3:-30}"
  for _ in $(seq 1 "${attempts}"); do
    if curl -sf "${url}" >/dev/null 2>&1; then
      log "${label} ready at ${url}"
      return 0
    fi
    sleep 2
  done
  log "WARN: ${label} not ready at ${url}"
  return 1
}

start_jenkins() {
  ensure_env
  mkdir -p "${ROOT_DIR}/reports"

  log "Starting Jenkins..."
  compose_up "${ROOT_DIR}/jenkins"

  if [[ "${SKIP_WAIT}" == "false" ]]; then
    log "Waiting for Jenkins..."
    wait_for_url "http://localhost:${JENKINS_PORT:-8080}/login" "Jenkins" 60 || true
  fi

  if [[ "${SKIP_SEED}" == "false" ]]; then
    bash "${ROOT_DIR}/scripts/seed-local-demo-job.sh" \
      "${PROJECT_NAME:-demo-project}" || log "Seed job skipped (Jenkins may still be initializing)"
  fi
}

start_apps() {
  ensure_env
  local project_root="${PROJECT_ROOT:-demo-project}"
  $FORCE_SAMPLE && project_root="sample-project"

  if [[ "${project_root}" == "sample-project" ]]; then
    log "Starting sample project (polyglot stack)..."
    compose_up "${ROOT_DIR}/sample-project"

    if [[ "${SKIP_WAIT}" == "false" ]]; then
      wait_for_url "http://localhost:${API_USERS_PORT:-8001}/health" "Users API" 30 || true
      wait_for_url "http://localhost:${API_PRODUCTS_PORT:-8002}/health" "Products API" 30 || true
      wait_for_url "http://localhost:${UI_PORT:-4200}" "Angular UI" 45 || true
    fi
    return
  fi

  log "Starting demo project..."
  compose_up "${ROOT_DIR}/demo-project"

  if [[ "${SKIP_WAIT}" == "false" ]]; then
    wait_for_url "http://localhost:${API_PORT:-8090}/health" "Demo API" 20 || true
  fi
}

print_summary() {
  local jenkins_port="${JENKINS_PORT:-8080}"
  local job="${PROJECT_NAME:-demo-project}"
  local project_root="${PROJECT_ROOT:-demo-project}"
  $FORCE_SAMPLE && project_root="sample-project"

  echo ""
  log "Ready:"
  if [[ "${SCOPE}" == "all" || "${SCOPE}" == "jenkins" ]]; then
    echo "  Jenkins     http://localhost:${jenkins_port}"
    echo "  Demo job    http://localhost:${jenkins_port}/job/${job}/"
    echo "  Login       ${JENKINS_ADMIN_USER:-admin} / (see config/.env)"
    echo ""
    echo "  Run pipeline: ./pipeline.sh jenkins build"
  fi
  if [[ "${SCOPE}" == "all" || "${SCOPE}" == "apps" ]]; then
    if [[ "${project_root}" == "sample-project" ]]; then
      echo "  UI          http://localhost:${UI_PORT:-4200}"
      echo "  Users API   http://localhost:${API_USERS_PORT:-8001}/api/users"
      echo "  Products API http://localhost:${API_PRODUCTS_PORT:-8002}/api/products"
    else
      echo "  Demo API    http://localhost:${API_PORT:-8090}/api/items"
      echo "  Health      http://localhost:${API_PORT:-8090}/health"
    fi
  fi
  echo ""
}

case "${SCOPE}" in
  all|jenkins)
    start_jenkins
    print_summary
    ;;
  apps)
    start_apps
    print_summary
    ;;
  *)
    echo "[start] Unknown scope: ${SCOPE}" >&2
    usage
    exit 1
    ;;
esac

log "Start complete."
