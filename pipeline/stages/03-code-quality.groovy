return {
    echo '=== Stage: Code Quality ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def ctr = env.CONTAINER_CMD ?: 'docker'

    sh """
        if command -v semgrep >/dev/null 2>&1; then
            semgrep scan --config p/default --json -o semgrep-report.json ${projectDir}/ || true
            echo 'Semgrep scan completed'
        else
            ${ctr} run --rm -v ${WORKSPACE}:/src returntocorp/semgrep semgrep scan --config p/default /src/${env.PROJECT_ROOT_DIR ?: 'demo-project'}/ || true
        fi
    """

    withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
        sh """
            if [ -n "\${SONAR_TOKEN}" ] && [ -n "\${SONAR_HOST_URL}" ]; then
                echo 'SonarQube scan would run here with token configured'
            else
                echo 'SonarQube skipped - token or host not configured'
            fi
        """
    }
}
