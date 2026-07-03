#!/usr/bin/env bash
# Enterprise CI/CD Pipeline - Primary CLI
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

# Prefer docker compose; fall back to podman compose (daemon must be running)
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  COMPOSE_CMD=(docker compose)
  CONTAINER_CMD=(docker)
elif command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
  COMPOSE_CMD=(podman compose)
  CONTAINER_CMD=(podman)
else
  COMPOSE_CMD=()
  CONTAINER_CMD=()
fi

log() { echo "[pipeline] $*"; }
err() { echo "[pipeline] ERROR: $*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Enterprise CI/CD Pipeline CLI

Usage: ./pipeline.sh <command> [subcommand] [options]

Commands:
  setup              First-time setup (copy .env, start Jenkins, seed job)
  validate           Validate pipeline.config.yml and .env
  jenkins up         Start Jenkins (Docker mode)
  jenkins down       Stop Jenkins
  jenkins logs       Tail Jenkins logs
  jenkins existing   Connect agent to existing Jenkins
  sample run         Start sample project locally
  sample stop        Stop sample project
  test unit          Run unit tests
  test e2e           Run Playwright E2E tests
  test integration   Run API integration tests
  pipeline dry-run   Validate Jenkinsfile and stage files
  demo               Run end-to-end demo (see scripts/run-demo.sh)
  help               Show this help

Examples:
  ./pipeline.sh setup
  ./pipeline.sh demo
  ./pipeline.sh demo --quick
  ./pipeline.sh jenkins up
  ./pipeline.sh sample run
  ./pipeline.sh test e2e

Optional: use 'make <target>' as shortcuts (delegates here).
EOF
}

cmd_setup() {
  bash "${ROOT_DIR}/scripts/setup-jenkins.sh"
}

cmd_validate() {
  bash "${ROOT_DIR}/scripts/validate-config.sh"
}

cmd_jenkins() {
  local sub="${1:-}"
  case "${sub}" in
    up)
      bash "${ROOT_DIR}/scripts/setup-jenkins.sh" --skip-env-copy
      ;;
    down)
      [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins down"
      cd "${ROOT_DIR}/jenkins" && "${COMPOSE_CMD[@]}" down
      ;;
    logs)
      [[ ${#CONTAINER_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins logs"
      "${CONTAINER_CMD[@]}" logs -f enterprise-jenkins
      ;;
    existing)
      [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins existing"
      cd "${ROOT_DIR}/jenkins" && "${COMPOSE_CMD[@]}" -f docker-compose.existing.yml up -d
      ;;
    *)
      err "Unknown jenkins subcommand: ${sub}. Use: up|down|logs|existing"
      ;;
  esac
}

cmd_sample() {
  local sub="${1:-}"
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for sample commands"
  case "${sub}" in
    run)
      cd "${ROOT_DIR}/sample-project" && "${COMPOSE_CMD[@]}" up -d --build
      log "Sample project running:"
      log "  UI:          http://localhost:${UI_PORT:-4200}"
      log "  API Users:   http://localhost:${API_USERS_PORT:-8001}"
      log "  API Products: http://localhost:${API_PRODUCTS_PORT:-8002}"
      ;;
    stop)
      cd "${ROOT_DIR}/sample-project" && "${COMPOSE_CMD[@]}" down
      ;;
    *)
      err "Unknown sample subcommand: ${sub}. Use: run|stop"
      ;;
  esac
}

cmd_test() {
  local sub="${1:-}"
  case "${sub}" in
    unit)
      cd "${ROOT_DIR}/sample-project/api-users" && pip3 install -q -r requirements.txt && python3 -m pytest tests/ -v
      cd "${ROOT_DIR}/sample-project/api-products" && pip3 install -q -r requirements.txt && python3 -m pytest tests/ -v
      ;;
    e2e)
      bash "${ROOT_DIR}/scripts/run-e2e.sh"
      ;;
    integration)
      bash "${ROOT_DIR}/scripts/run-integration.sh"
      ;;
    *)
      err "Unknown test subcommand: ${sub}. Use: unit|e2e|integration"
      ;;
  esac
}

cmd_demo() {
  bash "${ROOT_DIR}/scripts/run-demo.sh" "$@"
}

cmd_pipeline() {
  local sub="${1:-}"
  case "${sub}" in
    dry-run)
      log "Validating pipeline structure..."
      [[ -f "${ROOT_DIR}/pipeline/Jenkinsfile" ]] || err "Jenkinsfile not found"
      local count
      count=$(find "${ROOT_DIR}/pipeline/stages" -name "*.groovy" | wc -l | tr -d ' ')
      log "Found ${count} stage files"
      [[ -f "${CONFIG_DIR}/pipeline.config.yml" ]] || err "pipeline.config.yml not found"
      cmd_validate
      log "Pipeline dry-run passed"
      ;;
    *)
      err "Unknown pipeline subcommand: ${sub}. Use: dry-run"
      ;;
  esac
}

main() {
  local cmd="${1:-help}"
  shift || true

  case "${cmd}" in
    setup)       cmd_setup "$@" ;;
    validate)    cmd_validate "$@" ;;
    jenkins)     cmd_jenkins "$@" ;;
    sample)      cmd_sample "$@" ;;
    test)        cmd_test "$@" ;;
    pipeline)    cmd_pipeline "$@" ;;
    demo)        cmd_demo "$@" ;;
    help|--help|-h) usage ;;
    *) err "Unknown command: ${cmd}. Run './pipeline.sh help'" ;;
  esac
}

main "$@"
