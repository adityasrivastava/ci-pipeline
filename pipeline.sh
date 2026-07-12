#!/usr/bin/env bash
# Enterprise CI/CD Pipeline - Primary CLI
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"

log() { echo "[pipeline] $*"; }
err() { echo "[pipeline] ERROR: $*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Enterprise CI/CD Pipeline CLI

Usage: ./pipeline.sh <command> [subcommand] [options]

Commands:
  setup              First-time setup (copy .env, start Jenkins, seed job)
  start              Start Jenkins and seed demo pipeline job
  start jenkins      Same as start (Jenkins + seeded job)
  start apps         Start demo or sample app only (manual deploy)
  start sample       Start full sample project (polyglot stack)
  validate           Validate pipeline.config.yml and .env
  jenkins up         Start Jenkins (Docker mode)
  jenkins down       Stop Jenkins (keeps volumes/data)
  jenkins clean      Stop Jenkins and remove volumes (full reset)
  jenkins logs       Tail Jenkins logs
  jenkins existing   Connect agent to existing Jenkins
  jenkins seed       Create local demo job (no Git required)
  jenkins remove     Delete a local Jenkins job (keeps project files)
  jenkins build      Trigger demo pipeline build and wait
  demo               Run Jenkins demo (build → test → deploy in Jenkins)
  demo stop          Stop deployed demo app
  sample run         Start full sample project (polyglot stack)
  sample stop        Stop sample project
  test unit          Run unit tests
  test e2e           Run Playwright E2E tests
  test integration   Run API integration tests
  pipeline run       Run build → test → deploy locally (without Jenkins)
  pipeline dry-run   Validate Jenkinsfile and stage files
  onboard <name>     Create projects/<name>/pipeline.config.yml and validate
  clean              Tear down everything, remove volumes, clear reports
  reset              Clean + fresh Jenkins setup (start from scratch)
  teardown           Stop all stacks and Jenkins (removes volumes)
  teardown apps      Stop demo/sample/deploy stacks only
  teardown jenkins   Stop Jenkins only (keeps volumes)
  demo               Run end-to-end Jenkins demo (see scripts/run-demo.sh)
  help               Show this help

Examples:
  ./pipeline.sh setup
  ./pipeline.sh demo              # Jenkins pipeline demo
  ./pipeline.sh jenkins build     # re-run pipeline in Jenkins
  ./pipeline.sh onboard my-app --from-template --seed
  ./pipeline.sh reset
  ./pipeline.sh teardown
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
      bash "${ROOT_DIR}/scripts/teardown.sh" jenkins
      ;;
    clean)
      [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins clean"
      bash "${ROOT_DIR}/scripts/teardown.sh" jenkins --volumes
      ;;
    logs)
      [[ ${#CONTAINER_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins logs"
      "${CONTAINER_CMD[@]}" logs -f enterprise-jenkins
      ;;
    existing)
      [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for jenkins existing"
      cd "${ROOT_DIR}/jenkins" && "${COMPOSE_CMD[@]}" -f docker-compose.existing.yml up -d
      ;;
    seed)
      shift
      bash "${ROOT_DIR}/scripts/seed-local-demo-job.sh" "$@"
      ;;
    build)
      shift
      bash "${ROOT_DIR}/scripts/trigger-jenkins-build.sh" "$@"
      ;;
    remove|delete)
      shift
      bash "${ROOT_DIR}/scripts/remove-local-demo-job.sh" "$@"
      ;;
    *)
      err "Unknown jenkins subcommand: ${sub}. Use: up|down|clean|logs|existing|seed|remove|build"
      ;;
  esac
}

cmd_demo_project() {
  local sub="${1:-}"
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for demo commands"
  # shellcheck source=scripts/lib/compose.sh
  source "${ROOT_DIR}/scripts/lib/compose.sh"
  case "${sub}" in
    run)
      compose_up "${ROOT_DIR}/demo-project"
      log "Demo project running:"
      log "  API:    http://localhost:${API_PORT:-8090}/api/items"
      log "  Health: http://localhost:${API_PORT:-8090}/health"
      ;;
    stop)
      compose_down "${ROOT_DIR}/demo-project"
      ;;
    *)
      err "Unknown demo subcommand: ${sub}. Use: run|stop"
      ;;
  esac
}

cmd_sample() {
  local sub="${1:-}"
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for sample commands"
  # shellcheck source=scripts/lib/compose.sh
  source "${ROOT_DIR}/scripts/lib/compose.sh"
  case "${sub}" in
    run)
      compose_up "${ROOT_DIR}/sample-project"
      log "Sample project running:"
      log "  UI:          http://localhost:${UI_PORT:-4200}"
      log "  API Users:   http://localhost:${API_USERS_PORT:-8001}"
      log "  API Products: http://localhost:${API_PRODUCTS_PORT:-8002}"
      ;;
    stop)
      compose_down "${ROOT_DIR}/sample-project"
      ;;
    *)
      err "Unknown sample subcommand: ${sub}. Use: run|stop"
      ;;
  esac
}

cmd_test() {
  local sub="${1:-}"
  local project_root="${PROJECT_ROOT:-demo-project}"
  case "${sub}" in
    unit)
      if [[ "${project_root}" == "demo-project" ]]; then
        cd "${ROOT_DIR}/demo-project/api" && pip3 install -q -r requirements.txt && python3 -m pytest tests/ -v
      else
        cd "${ROOT_DIR}/sample-project/api-users" && pip3 install -q -r requirements.txt && python3 -m pytest tests/ -v
        cd "${ROOT_DIR}/sample-project/api-products" && pip3 install -q -r requirements.txt && python3 -m pytest tests/ -v
      fi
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
  case "${1:-}" in
    run|stop) cmd_demo_project "$@" ;;
    *)        bash "${ROOT_DIR}/scripts/run-demo.sh" "$@" ;;
  esac
}

cmd_start() {
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for start"
  bash "${ROOT_DIR}/scripts/start.sh" "$@"
}

cmd_teardown() {
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for teardown"
  bash "${ROOT_DIR}/scripts/teardown.sh" "$@"
}

cmd_clean() {
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for clean"
  bash "${ROOT_DIR}/scripts/clean-teardown.sh" "$@"
}

cmd_reset() {
  [[ ${#COMPOSE_CMD[@]} -gt 0 ]] || err "docker or podman required for reset"
  bash "${ROOT_DIR}/scripts/clean-teardown.sh" --setup "$@"
}

cmd_onboard() {
  bash "${ROOT_DIR}/scripts/onboard-project.sh" "$@"
}

cmd_pipeline() {
  local sub="${1:-}"
  case "${sub}" in
    run)
      [[ ${#CONTAINER_CMD[@]} -gt 0 ]] || err "docker or podman required for pipeline run"
      bash "${ROOT_DIR}/scripts/run-pipeline.sh"
      ;;
    dry-run)
      shift
      local project="${1:-${PROJECT_NAME:-}}"
      log "Validating pipeline structure..."
      [[ -f "${ROOT_DIR}/pipeline/Jenkinsfile" ]] || err "Jenkinsfile not found"
      local count
      count=$(find "${ROOT_DIR}/pipeline/stages" -name "*.groovy" | wc -l | tr -d ' ')
      log "Found ${count} stage files"
      [[ -f "${CONFIG_DIR}/pipeline.config.yml" ]] || err "pipeline.config.yml not found"
      if [[ -n "${project}" ]]; then
        [[ -f "${ROOT_DIR}/projects/${project}/pipeline.config.yml" ]] \
          || err "projects/${project}/pipeline.config.yml not found"
        bash "${ROOT_DIR}/scripts/validate-config.sh" "${project}"
      else
        cmd_validate
      fi
      log "Pipeline dry-run passed"
      ;;
    *)
      err "Unknown pipeline subcommand: ${sub}. Use: run|dry-run"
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
    start)       cmd_start "$@" ;;
    teardown)    cmd_teardown "$@" ;;
    clean)       cmd_clean "$@" ;;
    reset)       cmd_reset "$@" ;;
    onboard)     cmd_onboard "$@" ;;
    demo)        cmd_demo "$@" ;;
    help|--help|-h) usage ;;
    *) err "Unknown command: ${cmd}. Run './pipeline.sh help'" ;;
  esac
}

main "$@"
