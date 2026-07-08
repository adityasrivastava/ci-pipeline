#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/compose.sh
source "${ROOT_DIR}/scripts/lib/compose.sh"

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[setup] ERROR: docker or podman required (daemon must be running)" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

log() { echo "[setup] $*"; }

SKIP_ENV_COPY=false
[[ "${1:-}" == "--skip-env-copy" ]] && SKIP_ENV_COPY=true

if [[ "${SKIP_ENV_COPY}" == "false" ]]; then
  if [[ ! -f "${CONFIG_DIR}/.env" ]]; then
    cp "${CONFIG_DIR}/.env.example" "${CONFIG_DIR}/.env"
    log "Created config/.env from .env.example — edit before production use"
  else
    log "config/.env already exists, skipping copy"
  fi
fi

mkdir -p "${ROOT_DIR}/reports"

export CONTAINER_SOCK="${CONTAINER_SOCK:-/var/run/docker.sock}"
export JENKINS_CONTAINER_USER="${JENKINS_CONTAINER_USER:-}"

# macOS Podman: Jenkins container needs read/write access to the VM socket.
if [[ "$(uname -s)" == "Darwin" ]] && command -v podman >/dev/null 2>&1; then
  vm_sock=$(podman machine ssh -- readlink -f /var/run/docker.sock 2>/dev/null || true)
  if [[ -n "${vm_sock}" ]]; then
    podman machine ssh -- chmod 666 "${vm_sock}" 2>/dev/null || true
  fi
fi

log "Starting Jenkins..."
compose_down "${ROOT_DIR}/jenkins"
compose_up "${ROOT_DIR}/jenkins"

log "Waiting for Jenkins to be ready..."
jenkins_ready=false
for i in $(seq 1 36); do
  if curl -sf "http://localhost:${JENKINS_PORT:-8080}/login" >/dev/null 2>&1; then
    log "Jenkins is ready at http://localhost:${JENKINS_PORT:-8080}"
    jenkins_ready=true
    break
  fi
  if [[ "$((i % 6))" -eq 0 ]]; then
    log "Still waiting... (${i}/36)"
  fi
  sleep 5
done

if [[ "${jenkins_ready}" != "true" ]]; then
  log "ERROR: Jenkins not reachable at http://localhost:${JENKINS_PORT:-8080} after 3 minutes"
  log "If you recently changed jenkins/docker-compose.yml, run: ./pipeline.sh jenkins clean && ./pipeline.sh jenkins up"
  log "Container logs: podman logs enterprise-jenkins  (or docker logs enterprise-jenkins)"
  exit 1
fi

bash "${ROOT_DIR}/scripts/seed-local-demo-job.sh" || log "Seed job skipped (Jenkins may still be initializing)"

log "Setup complete. Run './pipeline.sh demo' or './pipeline.sh jenkins build'."
