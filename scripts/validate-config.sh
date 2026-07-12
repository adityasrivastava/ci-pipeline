#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
PROJECT_NAME="${1:-}"
ERRORS=0

# shellcheck source=scripts/lib/container.sh
source "${ROOT_DIR}/scripts/lib/container.sh"
# shellcheck source=scripts/lib/resolve-project-config.sh
source "${ROOT_DIR}/scripts/lib/resolve-project-config.sh"

log() { echo "[validate] $*"; }
fail() { log "FAIL: $*"; ERRORS=$((ERRORS + 1)); }

[[ -f "${CONFIG_DIR}/pipeline.config.yml" ]] || fail "Missing config/pipeline.config.yml (global fallback)"
[[ -f "${CONFIG_DIR}/.env.example" ]] || fail "Missing config/.env.example"

if [[ -n "${PROJECT_NAME}" ]]; then
  resolve_project_config "${PROJECT_NAME}"
  [[ -f "${PROJECT_CONFIG_FILE}" ]] || fail "Missing projects/${PROJECT_NAME}/pipeline.config.yml"
  log "OK: projects/${PROJECT_NAME}/pipeline.config.yml"
fi

if [[ -f "${CONFIG_DIR}/.env" ]]; then
  log "OK: config/.env exists"
else
  log "WARN: config/.env not found — run './pipeline.sh setup'"
fi

[[ -f "${ROOT_DIR}/pipeline/Jenkinsfile" ]] || fail "Missing pipeline/Jenkinsfile"

STAGE_COUNT=$(find "${ROOT_DIR}/pipeline/stages" -name "*.groovy" 2>/dev/null | wc -l | tr -d ' ')
if [[ "${STAGE_COUNT}" -lt 14 ]]; then
  fail "Expected 14 stage files, found ${STAGE_COUNT}"
else
  log "OK: ${STAGE_COUNT} stage files found"
fi

if [[ -n "${CONTAINER_RUNTIME:-}" ]]; then
  log "OK: container runtime (${CONTAINER_RUNTIME})"
else
  fail "Docker or Podman not installed"
fi

if [[ "${ERRORS}" -gt 0 ]]; then
  log "Validation failed with ${ERRORS} error(s)"
  exit 1
fi

log "Validation passed"
