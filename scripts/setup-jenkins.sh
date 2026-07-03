#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ENV_FILE="${CONFIG_DIR}/.env"

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  COMPOSE_CMD=(docker compose)
  CONTAINER_CMD=(docker)
elif command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
  COMPOSE_CMD=(podman compose)
  CONTAINER_CMD=(podman)
else
  echo "[setup] ERROR: docker or podman required (daemon must be running)" >&2
  exit 1
fi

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

log "Starting Jenkins..."
cd "${ROOT_DIR}/jenkins"
"${COMPOSE_CMD[@]}" up -d --build

log "Waiting for Jenkins to be ready..."
for i in $(seq 1 60); do
  if curl -sf "http://localhost:${JENKINS_PORT:-8080}/login" >/dev/null 2>&1; then
    log "Jenkins is ready at http://localhost:${JENKINS_PORT:-8080}"
    break
  fi
  sleep 5
done

bash "${ROOT_DIR}/scripts/seed-sample-job.sh" || log "Seed job skipped (Jenkins may still be initializing)"

log "Setup complete. Run './pipeline.sh sample run' to start the sample project."
