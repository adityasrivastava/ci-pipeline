#!/usr/bin/env bash
# Deploy via compose using images built in the Build stage (Jenkins + local).
# Avoids compose --build with buildx, which breaks on Podman ("proxy already running").
set -euo pipefail

usage() {
  echo "Usage: compose-deploy.sh <project_dir> <compose_project> <ctr> <docker_host> <registry> <project_name> <image_tag> <services_csv>"
  exit 1
}

[[ $# -ge 8 ]] || usage

PROJECT_DIR="$1"
COMPOSE_PROJECT="$2"
CTR="$3"
DOCKER_HOST="$4"
REGISTRY="$5"
PROJECT_NAME="$6"
IMAGE_TAG="$7"
SERVICES_CSV="$8"

export DOCKER_HOST="${DOCKER_HOST}"
export COMPOSE_PROJECT_NAME="${COMPOSE_PROJECT}"

cd "${PROJECT_DIR}"

# Jenkins exports global config/.env ports into the shell — clear so project .env wins.
unset API_PORT E2E_API_URL WEB_PORT UI_PORT API_USERS_PORT API_PRODUCTS_PORT 2>/dev/null || true

PROJECT_ENV="${PROJECT_DIR}/.env"
GLOBAL_ENV="$(cd "${PROJECT_DIR}/../.." && pwd)/config/.env"
ENV_FILE=""

if [[ -f "${PROJECT_ENV}" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "${PROJECT_ENV}"
  set +a
  ENV_FILE="${PROJECT_ENV}"
elif [[ -f "${GLOBAL_ENV}" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "${GLOBAL_ENV}"
  set +a
  ENV_FILE="${GLOBAL_ENV}"
fi

compose_cmd() {
  if [[ -n "${ENV_FILE}" && -f "${ENV_FILE}" ]]; then
    "${CTR}" compose --env-file "${ENV_FILE}" -f docker-compose.yml "$@"
  else
    "${CTR}" compose -f docker-compose.yml "$@"
  fi
}

compose_cmd down --remove-orphans 2>/dev/null || true

# Podman: remove stale containers/network that cause "proxy already running".
IFS=',' read -ra SERVICES <<< "${SERVICES_CSV}"
for svc in "${SERVICES[@]}"; do
  svc="${svc// /}"
  [[ -n "${svc}" ]] || continue
  "${CTR}" rm -f "${COMPOSE_PROJECT}-${svc}-1" 2>/dev/null || true
done

while IFS= read -r cid; do
  [[ -n "${cid}" ]] || continue
  "${CTR}" rm -f "${cid}" 2>/dev/null || true
done < <("${CTR}" ps -aq --filter "name=${COMPOSE_PROJECT}" 2>/dev/null || true)

"${CTR}" network rm "${COMPOSE_PROJECT}_default" 2>/dev/null || true

for svc in "${SERVICES[@]}"; do
  svc="${svc// /}"
  [[ -n "${svc}" ]] || continue
  compose_image="${COMPOSE_PROJECT}-${svc}:latest"
  if "${CTR}" tag "${REGISTRY}/${PROJECT_NAME}-${svc}:${IMAGE_TAG}" "${compose_image}" 2>/dev/null; then
    continue
  fi
  "${CTR}" tag "${REGISTRY}/${PROJECT_NAME}-${svc}:latest" "${compose_image}" 2>/dev/null || true
done

if ! compose_cmd up -d --no-build; then
  echo "[compose-deploy] --no-build failed; retrying with DOCKER_BUILDKIT=0"
  export DOCKER_BUILDKIT=0
  export COMPOSE_DOCKER_CLI_BUILD=0
  compose_cmd up -d --build
fi

sleep 5
compose_cmd ps
