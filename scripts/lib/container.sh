#!/usr/bin/env bash
# Detect container runtime (docker or podman). Source from other scripts.
# Sets: CONTAINER_RUNTIME, CONTAINER_CMD, COMPOSE_CMD, CONTAINER_SOCK

container_normalize_sock() {
  local sock="${1:-}"
  # Compose volume mounts need a filesystem path, not a DOCKER_HOST URI.
  sock="${sock#unix://}"

  # macOS Podman: keep the RemoteSocket VM path for nested container mounts.
  # /var/run/docker.sock is a host shim that bind-mounts as an inaccessible tmpfs.
  if [[ "$(uname -s)" == "Darwin" ]] && [[ "${CONTAINER_RUNTIME:-}" == "podman" ]] && [[ -n "${sock}" ]]; then
    echo "${sock}"
    return 0
  fi

  if [[ ! -e "${sock}" ]] && [[ -e "/var/run/docker.sock" ]]; then
    sock="/var/run/docker.sock"
  fi

  if [[ -z "${sock}" ]]; then
    echo "/var/run/docker.sock"
  else
    echo "${sock}"
  fi
}

container_detect_jenkins_user() {
  local sock="${CONTAINER_SOCK:-/var/run/docker.sock}"

  # macOS Podman: ensure VM socket is group-writable for nested containers.
  if [[ "$(uname -s)" == "Darwin" ]] && command -v podman >/dev/null 2>&1; then
    local vm_sock
    vm_sock=$(podman machine ssh -- readlink -f /var/run/docker.sock 2>/dev/null || true)
    if [[ -n "${vm_sock}" ]]; then
      podman machine ssh -- chmod 666 "${vm_sock}" 2>/dev/null || true
    fi
    return 0
  fi

  if [[ -e "${sock}" ]]; then
    local sock_uid sock_gid
    sock_uid=$(stat -c '%u' "${sock}" 2>/dev/null || stat -f '%u' "${sock}" 2>/dev/null || echo "")
    sock_gid=$(stat -c '%g' "${sock}" 2>/dev/null || stat -f '%g' "${sock}" 2>/dev/null || echo "")
    if [[ -n "${sock_uid}" && "${sock_uid}" != "0" ]]; then
      export JENKINS_CONTAINER_USER="${sock_uid}:${sock_gid:-${sock_uid}}"
    fi
  fi
}

container_detect() {
  CONTAINER_RUNTIME=""
  CONTAINER_CMD=()
  COMPOSE_CMD=()
  CONTAINER_SOCK=""

  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    CONTAINER_RUNTIME=docker
    CONTAINER_SOCK="/var/run/docker.sock"
  elif command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
    CONTAINER_RUNTIME=podman
    CONTAINER_SOCK="$(podman info -f '{{.Host.RemoteSocket.Path}}' 2>/dev/null || echo "/run/podman/podman.sock")"
    CONTAINER_SOCK="$(container_normalize_sock "${CONTAINER_SOCK}")"
  else
    return 1
  fi

  CONTAINER_CMD=("${CONTAINER_RUNTIME}")
  COMPOSE_CMD=("${CONTAINER_RUNTIME}" compose)
  export CONTAINER_RUNTIME CONTAINER_SOCK
  container_detect_jenkins_user
  return 0
}

container_ensure_cmds() {
  if [[ -z "${CONTAINER_RUNTIME:-}" ]]; then
    return 1
  fi
  CONTAINER_CMD=("${CONTAINER_RUNTIME}")
  COMPOSE_CMD=("${CONTAINER_RUNTIME}" compose)
  if [[ -z "${CONTAINER_SOCK:-}" ]]; then
    if [[ "${CONTAINER_RUNTIME}" == "podman" ]]; then
      CONTAINER_SOCK="$(podman info -f '{{.Host.RemoteSocket.Path}}' 2>/dev/null || echo "/run/podman/podman.sock")"
    else
      CONTAINER_SOCK="/var/run/docker.sock"
    fi
  fi
  CONTAINER_SOCK="$(container_normalize_sock "${CONTAINER_SOCK}")"
  export CONTAINER_RUNTIME CONTAINER_SOCK
  container_detect_jenkins_user
  return 0
}

if [[ -z "${CONTAINER_RUNTIME:-}" ]]; then
  container_detect 2>/dev/null || {
    CONTAINER_RUNTIME=""
    CONTAINER_CMD=()
    COMPOSE_CMD=()
    CONTAINER_SOCK=""
  }
fi
container_ensure_cmds 2>/dev/null || true
