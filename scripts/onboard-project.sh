#!/usr/bin/env bash
# Create projects/<name>/pipeline.config.yml and wire .env, then validate.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"
GLOBAL_CONFIG="${ROOT_DIR}/config/pipeline.config.yml"
PROJECTS_DIR="${ROOT_DIR}/projects"

# shellcheck source=scripts/lib/resolve-project-config.sh
source "${ROOT_DIR}/scripts/lib/resolve-project-config.sh"

log() { echo "[onboard] $*"; }
fail() { log "ERROR: $*"; exit 1; }

usage() {
  cat <<'EOF'
Onboard a project under projects/<name>/ with its own pipeline.config.yml.

Usage: ./pipeline.sh onboard <project-name> [options]

Options:
  --from-template   Copy projects/_template to projects/<name> if missing
  --seed            Create/update Jenkins job after validation
  --build           Implies --seed; trigger build and wait

Examples:
  ./pipeline.sh onboard my-app --from-template
  ./pipeline.sh onboard my-app --seed --build
EOF
  exit 1
}

[[ $# -ge 1 ]] || usage

PROJECT_NAME="$1"
shift

FROM_TEMPLATE=false
DO_SEED=false
DO_BUILD=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --from-template) FROM_TEMPLATE=true ;;
    --seed) DO_SEED=true ;;
    --build) DO_SEED=true; DO_BUILD=true ;;
    -h|--help) usage ;;
    *) fail "Unknown option: $1" ;;
  esac
  shift
done

[[ "${PROJECT_NAME}" != "_template" ]] || fail "Cannot onboard the _template folder as a project"

PROJECT_DIR="${PROJECTS_DIR}/${PROJECT_NAME}"
PROJECT_ROOT="projects/${PROJECT_NAME}"
PROJECT_CONFIG="${PROJECT_DIR}/pipeline.config.yml"
TEMPLATE_DIR="${PROJECTS_DIR}/_template"
TEMPLATE_CONFIG="${TEMPLATE_DIR}/pipeline.config.yml"

if [[ ! -d "${PROJECT_DIR}" ]]; then
  if [[ "${FROM_TEMPLATE}" == true ]]; then
    [[ -d "${TEMPLATE_DIR}" ]] || fail "Missing scaffold: ${TEMPLATE_DIR}"
    log "Creating ${PROJECT_DIR} from _template"
    cp -r "${TEMPLATE_DIR}" "${PROJECT_DIR}"
  else
    fail "Project not found: ${PROJECT_DIR}. Create it or pass --from-template"
  fi
fi

if [[ ! -f "${PROJECT_CONFIG}" ]]; then
  if [[ -f "${TEMPLATE_CONFIG}" ]]; then
    log "Creating ${PROJECT_CONFIG} from _template"
    cp "${TEMPLATE_CONFIG}" "${PROJECT_CONFIG}"
  else
    fail "Missing template config: ${TEMPLATE_CONFIG}"
  fi
fi

log "Configuring project profile: ${PROJECT_CONFIG}"

python3 - "${PROJECT_CONFIG}" "${PROJECT_NAME}" "${PROJECT_ROOT}" <<'PY'
import re
import sys

path, name, root = sys.argv[1:4]
with open(path, encoding="utf-8") as f:
    content = f.read()

if not re.search(r"(?m)^project:\s*$", content):
    print(f"Could not find project: block in {path}", file=sys.stderr)
    sys.exit(1)

content = re.sub(r"(?m)^  name: .*", f"  name: {name}", content, count=1)
content = re.sub(r"(?m)^  root: .*", f"  root: {root}", content, count=1)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)
PY

if [[ ! -f "${ENV_FILE}" ]]; then
  cp "${ROOT_DIR}/config/.env.example" "${ENV_FILE}"
  log "Created ${ENV_FILE} from .env.example"
fi

python3 - "${ENV_FILE}" "${PROJECT_NAME}" "${PROJECT_ROOT}" <<'PY'
import re
import sys

path, name, root = sys.argv[1:4]
with open(path, encoding="utf-8") as f:
    lines = f.read().splitlines()

def set_kv(key: str, value: str) -> None:
    global lines
    pattern = re.compile(rf"^{re.escape(key)}=")
    for i, line in enumerate(lines):
        if pattern.match(line):
            lines[i] = f"{key}={value}"
            return
    lines.append(f"{key}={value}")

set_kv("PROJECT_NAME", name)
set_kv("PROJECT_ROOT", root)

with open(path, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
PY

log "Validating configuration..."
bash "${ROOT_DIR}/scripts/validate-config.sh" "${PROJECT_NAME}"
bash "${ROOT_DIR}/pipeline.sh" pipeline dry-run "${PROJECT_NAME}"

log "Onboard complete for ${PROJECT_NAME}"
log "  Project dir:  ${PROJECT_DIR}"
log "  Config file:  ${PROJECT_CONFIG}"
log "  Jenkins job:  ./pipeline.sh jenkins seed ${PROJECT_NAME}"

if [[ "${DO_SEED}" == true ]]; then
  bash "${ROOT_DIR}/scripts/seed-local-demo-job.sh" "${PROJECT_NAME}"
fi

if [[ "${DO_BUILD}" == true ]]; then
  bash "${ROOT_DIR}/scripts/trigger-jenkins-build.sh" "${PROJECT_NAME}"
fi
