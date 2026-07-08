#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[integration] ERROR: docker or podman required" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

PROJECT_ROOT="${PROJECT_ROOT:-demo-project}"

if [[ "${PROJECT_ROOT}" == "demo-project" ]]; then
  API_URL="${E2E_API_URL:-http://localhost:${API_PORT:-8080}}"
  echo "[integration] Starting demo project..."
  cd "${ROOT_DIR}/demo-project"
  "${COMPOSE_CMD[@]}" up -d --build
  sleep 5

  echo "[integration] Testing ${API_URL}/health"
  curl -sf "${API_URL}/health" | grep -q '"status":"ok"'

  echo "[integration] Testing ${API_URL}/api/items"
  curl -sf "${API_URL}/api/items" | grep -q 'items'

  echo "[integration] All integration tests passed"
  exit 0
fi

USERS_URL="${E2E_API_USERS_URL:-http://localhost:8001}"
PRODUCTS_URL="${E2E_API_PRODUCTS_URL:-http://localhost:8002}"

echo "[integration] Starting sample project..."
cd "${ROOT_DIR}/sample-project"
"${COMPOSE_CMD[@]}" up -d --build
sleep 8

echo "[integration] Testing ${USERS_URL}/health"
curl -sf "${USERS_URL}/health" | grep -q '"status":"ok"'

echo "[integration] Testing ${PRODUCTS_URL}/health"
curl -sf "${PRODUCTS_URL}/health" | grep -q '"status":"ok"'

echo "[integration] Testing ${USERS_URL}/api/users"
curl -sf "${USERS_URL}/api/users" | grep -q 'users'

echo "[integration] Testing ${PRODUCTS_URL}/api/products"
curl -sf "${PRODUCTS_URL}/api/products" | grep -q 'products'

echo "[integration] All integration tests passed"
