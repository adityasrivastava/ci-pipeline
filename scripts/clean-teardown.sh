#!/usr/bin/env bash
# Full local reset: stop all stacks, remove volumes, clear artifacts, optionally re-setup.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"
ENV_EXAMPLE="${CONFIG_DIR}/.env.example"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/compose.sh
source "${ROOT_DIR}/scripts/lib/compose.sh"

RESET_ENV=false
RUN_SETUP=false

usage() {
  cat <<'EOF'
Clean and tear down local pipeline infrastructure to start from scratch.

Usage: ./scripts/clean-teardown.sh [options]

Options:
  --reset-env   Replace config/.env from config/.env.example (backs up existing)
  --setup       Run first-time setup after teardown (fresh Jenkins + seeded job)
  -h, --help    Show this help

Examples:
  ./pipeline.sh clean                 # stop everything, remove volumes, clear reports
  ./pipeline.sh reset                 # clean + start Jenkins from scratch
  ./pipeline.sh reset --reset-env     # also reset config/.env to defaults
EOF
}

for arg in "$@"; do
  case "${arg}" in
    --reset-env) RESET_ENV=true ;;
    --setup) RUN_SETUP=true ;;
    -h|--help|help)
      usage
      exit 0
      ;;
    *)
      echo "[clean] ERROR: unknown option: ${arg}" >&2
      usage
      exit 1
      ;;
  esac
done

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[clean] ERROR: docker or podman required" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

log() { echo "[clean] $*"; }

teardown_onboarded_projects() {
  local dir name
  for dir in "${ROOT_DIR}"/projects/*/; do
    [[ -d "${dir}" ]] || continue
    name="$(basename "${dir}")"
    [[ "${name}" == "_template" ]] && continue
    [[ -f "${dir}/docker-compose.yml" ]] || continue
    log "Stopping onboarded project stack: ${name}..."
    compose_down "${dir}" "" true
  done
}

reset_env_file() {
  [[ -f "${ENV_EXAMPLE}" ]] || {
    log "WARN: ${ENV_EXAMPLE} not found; skipping env reset"
    return 0
  }
  if [[ -f "${ENV_FILE}" ]]; then
    local backup="${ENV_FILE}.bak.$(date +%Y%m%d%H%M%S)"
    cp "${ENV_FILE}" "${backup}"
    log "Backed up config/.env to $(basename "${backup}")"
  fi
  cp "${ENV_EXAMPLE}" "${ENV_FILE}"
  log "Reset config/.env from .env.example"
}

log "Tearing down all stacks (containers + volumes)..."
bash "${ROOT_DIR}/scripts/teardown.sh" all

log "Stopping onboarded project stacks..."
teardown_onboarded_projects

if [[ -d "${ROOT_DIR}/reports" ]]; then
  log "Clearing reports/..."
  find "${ROOT_DIR}/reports" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
else
  mkdir -p "${ROOT_DIR}/reports"
fi

if $RESET_ENV; then
  reset_env_file
fi

if $RUN_SETUP; then
  log "Running setup (fresh Jenkins + seeded demo job)..."
  if $RESET_ENV; then
    bash "${ROOT_DIR}/scripts/setup-jenkins.sh" --skip-env-copy
  else
    bash "${ROOT_DIR}/scripts/setup-jenkins.sh"
  fi
  log "Reset complete. Jenkins: http://localhost:${JENKINS_PORT:-8080}"
else
  log "Clean complete. Run './pipeline.sh setup' or './pipeline.sh reset' to start again."
fi
