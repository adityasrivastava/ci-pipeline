#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

if command -v docker >/dev/null 2>&1; then
  COMPOSE_CMD=(docker compose)
elif command -v podman >/dev/null 2>&1; then
  COMPOSE_CMD=(podman compose)
else
  echo "[integration] ERROR: docker or podman required" >&2
  exit 1
fi

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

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
