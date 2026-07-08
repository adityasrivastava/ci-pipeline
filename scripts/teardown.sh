#!/usr/bin/env bash
# Tear down local pipeline infrastructure (apps, deploy stacks, Jenkins).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/compose.sh
source "${ROOT_DIR}/scripts/lib/compose.sh"

SCOPE="${1:-all}"
REMOVE_VOLUMES=false

usage() {
  cat <<'EOF'
Tear down local pipeline infrastructure.

Usage: ./scripts/teardown.sh [scope] [--volumes]

Scopes:
  all       Stop apps, deploy stacks, and Jenkins (default; removes volumes)
  apps      Stop demo/sample and pipeline deploy stacks only
  jenkins   Stop Jenkins controller and agent only

Options:
  --volumes   Remove named volumes (resets Jenkins data, compose state)

Examples:
  ./pipeline.sh teardown
  ./pipeline.sh teardown apps
  ./pipeline.sh teardown jenkins --volumes
  ./pipeline.sh jenkins clean
EOF
}

for arg in "$@"; do
  case "${arg}" in
    --volumes) REMOVE_VOLUMES=true ;;
    -h|--help|help)
      usage
      exit 0
      ;;
  esac
done

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[teardown] ERROR: docker or podman required" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

log() { echo "[teardown] $*"; }

teardown_apps() {
  log "Stopping demo and sample projects..."
  compose_down "${ROOT_DIR}/demo-project" "" "${REMOVE_VOLUMES}"
  compose_down "${ROOT_DIR}/sample-project" "" "${REMOVE_VOLUMES}"

  local name="${PROJECT_NAME:-demo-project}"
  log "Stopping pipeline deploy stacks..."
  for env in dev staging prod; do
    compose_down "" "${name}-${env}" "${REMOVE_VOLUMES}"
    compose_down "" "sample-${env}" "${REMOVE_VOLUMES}"
  done
}

teardown_jenkins() {
  log "Stopping Jenkins stack..."
  compose_down "${ROOT_DIR}/jenkins" "" "${REMOVE_VOLUMES}"
  local env_file
  env_file="$(compose_env_file)"
  local -a flags=(down --remove-orphans)
  $REMOVE_VOLUMES && flags+=(-v)
  (cd "${ROOT_DIR}/jenkins" && "${COMPOSE_CMD[@]}" --env-file "${env_file}" \
    -f docker-compose.existing.yml "${flags[@]}") 2>/dev/null || true
}

case "${SCOPE}" in
  all)
    REMOVE_VOLUMES=true
    teardown_apps
    teardown_jenkins
    ;;
  apps)
    teardown_apps
    ;;
  jenkins)
    teardown_jenkins
    ;;
  *)
    echo "[teardown] Unknown scope: ${SCOPE}" >&2
    usage
    exit 1
    ;;
esac

if $REMOVE_VOLUMES; then
  log "Teardown complete (containers stopped, volumes removed)."
else
  log "Teardown complete (containers stopped, volumes kept)."
fi
