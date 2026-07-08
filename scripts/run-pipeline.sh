#!/usr/bin/env bash
# Run the simple build → test → deploy pipeline locally (mirrors Jenkins stages).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/compose.sh
source "${ROOT_DIR}/scripts/lib/compose.sh"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[pipeline] ERROR: docker or podman required (daemon must be running)" >&2
  exit 1
}

PROJECT_NAME="${PROJECT_NAME:-demo-project}"
PROJECT_ROOT="${PROJECT_ROOT:-demo-project}"
DOCKER_REGISTRY="${DOCKER_REGISTRY:-ghcr.io/myorg}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
API_PORT="${API_PORT:-8090}"
API_URL="${E2E_API_URL:-http://localhost:${API_PORT}}"

PROJECT_DIR="${ROOT_DIR}/${PROJECT_ROOT}"
SERVICE="api"

log() { echo "[pipeline] $*"; }
step() {
  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Stage: $*"
  echo "══════════════════════════════════════════════════════════════"
}

wait_for_url() {
  local url="$1"
  local attempts="${2:-20}"
  for _ in $(seq 1 "${attempts}"); do
    if curl -sf "${url}" >/dev/null 2>&1; then
      return 0
    fi
    sleep 2
  done
  return 1
}

step "Build"
log "Building image for ${SERVICE} (${CONTAINER_RUNTIME})..."
"${CONTAINER_CMD[@]}" build \
  -t "${DOCKER_REGISTRY}/${PROJECT_NAME}-${SERVICE}:${IMAGE_TAG}" \
  -t "${DOCKER_REGISTRY}/${PROJECT_NAME}-${SERVICE}:latest" \
  "${PROJECT_DIR}/${SERVICE}/"
log "Build complete."

step "Unit Tests"
log "Running pytest..."
cd "${PROJECT_DIR}/${SERVICE}"
python3 -m pip install -q -r requirements.txt -r requirements-dev.txt 2>/dev/null \
  || python3 -m pip install -q -r requirements.txt
python3 -m pytest tests/ -v
log "All unit tests passed."

step "Deploy Dev"
log "Deploying to dev (${CONTAINER_RUNTIME} compose)..."
export COMPOSE_PROJECT_NAME="${PROJECT_NAME}-dev"
compose_up "${PROJECT_DIR}" "${PROJECT_NAME}-dev"
sleep 5
(cd "${PROJECT_DIR}" && "${COMPOSE_CMD[@]}" --env-file "${ENV_FILE}" ps)

log "Waiting for API at ${API_URL}/health..."
wait_for_url "${API_URL}/health" 20 || {
  log "ERROR: API did not become healthy at ${API_URL}/health"
  exit 1
}

curl -sf "${API_URL}/health" | grep -q '"status":"ok"'
curl -sf "${API_URL}/api/items" | grep -q 'items'

echo ""
echo "══════════════════════════════════════════════════════════════"
echo "  Pipeline complete — build → test → deploy"
echo "══════════════════════════════════════════════════════════════"
echo ""
echo "  Runtime: ${CONTAINER_RUNTIME}"
echo "  API:     ${API_URL}/api/items"
echo "  Health:  ${API_URL}/health"
echo ""
echo "  Stop:    ./pipeline.sh demo stop"
echo ""
