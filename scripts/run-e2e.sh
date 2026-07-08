#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"

[[ -n "${CONTAINER_RUNTIME:-}" ]] || {
  echo "[e2e] ERROR: docker or podman required" >&2
  exit 1
}

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

UI_DIR="${ROOT_DIR}/sample-project/ui"
BASE_URL="${E2E_BASE_URL:-http://localhost:4200}"

echo "[e2e] Ensuring sample project is running..."
cd "${ROOT_DIR}/sample-project"
"${COMPOSE_CMD[@]}" up -d --build
sleep 8

echo "[e2e] Running Playwright tests against ${BASE_URL}..."
cd "${UI_DIR}"
npm ci --silent 2>/dev/null || npm install --silent
npx playwright install chromium 2>/dev/null || true
E2E_BASE_URL="${BASE_URL}" npx playwright test --reporter=list

echo "[e2e] Tests completed"
