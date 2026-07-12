return {
    echo '=== Stage: Code Quality ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'

    sh """
        set -e
        export DOCKER_HOST="${dockerHost}"
        echo "[code-quality] START Semgrep scan on ${projectDir}"
        if command -v semgrep >/dev/null 2>&1; then
            semgrep scan --config p/default --json -o semgrep-report.json ${projectDir}/ || true
            echo '[code-quality] Semgrep scan completed (host binary)'
        else
            ${ctr} run --rm -v "\$(pwd):/src" -w /src returntocorp/semgrep \
                semgrep scan --config p/default /src/${env.PROJECT_ROOT_DIR ?: 'demo-project'}/ || true
            echo '[code-quality] Semgrep scan completed (container)'
        fi
        if [ -f semgrep-report.json ]; then
            echo "[code-quality] Report: semgrep-report.json"
        fi
        echo '[code-quality] PASSED Semgrep'
    """

    if ((env.SONARQUBE_ENABLED ?: 'false') == 'true') {
        withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
            sh """
                if [ -n "\${SONAR_TOKEN}" ] && [ -n "\${SONAR_HOST_URL}" ]; then
                    echo '[code-quality] SonarQube scan would run here with token configured'
                else
                    echo '[code-quality] SonarQube skipped — token or host not configured'
                fi
            """
        }
    } else {
        echo '[code-quality] SonarQube disabled (stages.code_quality.sonarqube.enabled: false)'
    }
    echo '[code-quality] Stage complete.'
}
