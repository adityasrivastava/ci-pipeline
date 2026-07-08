#!/usr/bin/env bash
# Detect container runtime for Jenkins pipeline steps.
# Prints "<cmd>|<socket_path>" (e.g. docker|/var/run/docker.sock).
set -euo pipefail

try_sock() {
  local sock="$1"
  export DOCKER_HOST="unix://${sock}"

  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    echo "docker|${sock}"
    return 0
  fi

  if command -v podman >/dev/null 2>&1 && podman --url "unix://${sock}" info >/dev/null 2>&1; then
    echo "podman|${sock}"
    return 0
  fi

  return 1
}

for sock in /var/run/docker.sock /run/podman/podman.sock /run/user/501/podman/podman.sock; do
  if try_sock "${sock}"; then
    exit 0
  fi
done

echo "ERROR: Cannot reach container socket (tried /var/run/docker.sock and podman paths)" >&2
echo "ERROR: Restart Jenkins: ./pipeline.sh jenkins down && ./pipeline.sh jenkins up" >&2
exit 1
