#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${ROOT_DIR}/config"
ERRORS=0

if command -v docker >/dev/null 2>&1; then
  COMPOSE_BIN="docker"
elif command -v podman >/dev/null 2>&1; then
  COMPOSE_BIN="podman"
else
  COMPOSE_BIN=""
fi

log() { echo "[validate] $*"; }
fail() { log "FAIL: $*"; ERRORS=$((ERRORS + 1)); }

[[ -f "${CONFIG_DIR}/pipeline.config.yml" ]] || fail "Missing config/pipeline.config.yml"
[[ -f "${CONFIG_DIR}/.env.example" ]] || fail "Missing config/.env.example"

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

[[ -n "${COMPOSE_BIN}" ]] || fail "Docker or Podman not installed"

if [[ "${ERRORS}" -gt 0 ]]; then
  log "Validation failed with ${ERRORS} error(s)"
  exit 1
fi

log "Validation passed"
