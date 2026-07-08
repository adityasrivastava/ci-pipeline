#!/usr/bin/env bash
# Shared compose helpers — ensures config/.env is always passed to compose.
set -euo pipefail

compose_env_file() {
  local root="${ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
  echo "${root}/config/.env"
}

compose_runtime_env() {
  local root="${ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
  # shellcheck source=scripts/lib/container.sh
  source "${root}/scripts/lib/container.sh"
  export CONTAINER_SOCK="${CONTAINER_SOCK:-/var/run/docker.sock}"
  export JENKINS_CONTAINER_USER="${JENKINS_CONTAINER_USER:-jenkins}"
}

# Remove stale containers that block port bindings (podman: "proxy already running").
compose_preflight() {
  local dir="$1"
  local project="${2:-}"
  local env_file
  env_file="$(compose_env_file)"

  if [[ -n "${project}" ]]; then
    "${COMPOSE_CMD[@]}" --env-file "${env_file}" -p "${project}" down --remove-orphans 2>/dev/null || true
  else
    (cd "${dir}" && "${COMPOSE_CMD[@]}" --env-file "${env_file}" down --remove-orphans) 2>/dev/null || true
  fi

  if [[ -n "${CONTAINER_CMD:-}" ]]; then
    local name
    while IFS= read -r name; do
      [[ -n "${name}" ]] || continue
      local status
      status="$("${CONTAINER_CMD[@]}" inspect -f '{{.State.Status}}' "${name}" 2>/dev/null || echo "")"
      if [[ "${status}" == "created" || "${status}" == "exited" ]]; then
        "${CONTAINER_CMD[@]}" rm -f "${name}" 2>/dev/null || true
      fi
    done < <("${CONTAINER_CMD[@]}" ps -a --filter "name=^$(basename "${dir}")" --format '{{.Names}}' 2>/dev/null || true)
  fi
}

compose_up() {
  local dir="$1"
  local project="${2:-}"
  local env_file
  env_file="$(compose_env_file)"
  compose_runtime_env

  compose_preflight "${dir}" "${project}"

  if [[ -n "${project}" ]]; then
    "${COMPOSE_CMD[@]}" --env-file "${env_file}" -p "${project}" up -d --build
  else
    (cd "${dir}" && "${COMPOSE_CMD[@]}" --env-file "${env_file}" up -d --build --force-recreate)
  fi
}

compose_down() {
  local dir="$1"
  local project="${2:-}"
  local remove_volumes="${3:-false}"
  local env_file
  env_file="$(compose_env_file)"
  compose_runtime_env
  local -a flags=(down --remove-orphans)
  [[ "${remove_volumes}" == "true" ]] && flags+=(-v)

  if [[ -n "${project}" ]]; then
    "${COMPOSE_CMD[@]}" --env-file "${env_file}" -p "${project}" "${flags[@]}" 2>/dev/null || true
  else
    (cd "${dir}" && "${COMPOSE_CMD[@]}" --env-file "${env_file}" "${flags[@]}") 2>/dev/null || true
  fi
}
