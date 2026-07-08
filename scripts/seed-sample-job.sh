#!/usr/bin/env bash
# Create the sample-project Pipeline job in Jenkins (local file:// Git checkout).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/config/.env"

# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && source "${ENV_FILE}"

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
JENKINS_USER="${JENKINS_ADMIN_USER:-admin}"
JENKINS_PASS="${JENKINS_ADMIN_PASSWORD:-changeme}"
JOB_NAME="${1:-sample-project}"
REPO_URL="${LOCAL_GIT_URL:-file:///workspace/ci-pipeline}"
SCRIPT_PATH="${JENKINS_SCRIPT_PATH:-pipeline/Jenkinsfile}"
GIT_BRANCH="${LOCAL_GIT_BRANCH:-*/main}"

log() { echo "[seed] $*"; }

ensure_git_repo() {
  if git -C "${ROOT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    log "Git repo detected at ${ROOT_DIR}"
    return 0
  fi

  log "Initializing local git repo (required for Jenkins SCM checkout)..."
  git -C "${ROOT_DIR}" init -b main
  git -C "${ROOT_DIR}" config user.email "jenkins@localhost"
  git -C "${ROOT_DIR}" config user.name "Jenkins Local"
  git -C "${ROOT_DIR}" add -A
  git -C "${ROOT_DIR}" commit -m "Local pipeline demo" || true
}

wait_for_jenkins() {
  for _ in $(seq 1 30); do
    if curl -sf "${JENKINS_URL}/login" >/dev/null 2>&1; then
      return 0
    fi
    sleep 2
  done
  log "ERROR: Jenkins not reachable at ${JENKINS_URL}"
  exit 1
}

get_crumb() {
  curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/crumbIssuer/api/json" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); print(f\"{d['crumbRequestField']}:{d['crumb']}\")"
}

job_exists() {
  curl -sf -o /dev/null -w "%{http_code}" -u "${JENKINS_USER}:${JENKINS_PASS}" \
    "${JENKINS_URL}/job/${JOB_NAME}/api/json" | grep -q 200
}

create_job() {
  local crumb="$1"
  local config_file
  config_file="$(mktemp)"

  cat > "${config_file}" <<EOF
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job">
  <description>Enterprise CI/CD sample pipeline (local repo)</description>
  <keepDependencies>false</keepDependencies>
  <properties/>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition" plugin="workflow-cps">
    <scm class="hudson.plugins.git.GitSCM" plugin="git">
      <configVersion>2</configVersion>
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>${REPO_URL}</url>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>${GIT_BRANCH}</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
      <doGenerateSubmoduleConfigurations>false</doGenerateSubmoduleConfigurations>
      <submoduleCfg class="empty-list"/>
      <extensions/>
    </scm>
    <scriptPath>${SCRIPT_PATH}</scriptPath>
    <lightweight>false</lightweight>
  </definition>
  <triggers/>
  <disabled>false</disabled>
</flow-definition>
EOF

  if job_exists; then
    log "Updating existing job: ${JOB_NAME}"
    curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
      -H "${crumb}" \
      -X POST \
      --data-binary @"${config_file}" \
      -H "Content-Type: application/xml" \
      "${JENKINS_URL}/job/${JOB_NAME}/config.xml" >/dev/null
  else
    log "Creating job: ${JOB_NAME}"
    curl -sf -u "${JENKINS_USER}:${JENKINS_PASS}" \
      -H "${crumb}" \
      -X POST \
      --data-binary @"${config_file}" \
      -H "Content-Type: application/xml" \
      "${JENKINS_URL}/createItem?name=${JOB_NAME}" >/dev/null
  fi

  rm -f "${config_file}"
}

ensure_git_repo
wait_for_jenkins
CRUMB="$(get_crumb)"
create_job "${CRUMB}"

log "Job ready: ${JENKINS_URL}/job/${JOB_NAME}/"
log "Open the job and click 'Build Now' to run the pipeline."
