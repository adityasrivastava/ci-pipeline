#!/usr/bin/env bash
# Resolve pipeline config path: per-project first, then global fallback.
# Usage: source scripts/lib/resolve-project-config.sh
#        resolve_project_config [project-name]
# Sets: PROJECT_CONFIG_FILE (absolute path)

resolve_project_config() {
  local root_dir="${ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
  local name="${1:-${PROJECT_NAME:-}}"

  if [[ -n "${name}" ]]; then
    local project_config="${root_dir}/projects/${name}/pipeline.config.yml"
    if [[ -f "${project_config}" ]]; then
      PROJECT_CONFIG_FILE="${project_config}"
      return 0
    fi
  fi

  PROJECT_CONFIG_FILE="${root_dir}/config/pipeline.config.yml"
}
