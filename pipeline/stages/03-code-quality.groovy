return {
    echo '=== Stage: Code Quality ==='
    def projectDir = "${WORKSPACE}/sample-project"

    sh """
        if command -v semgrep >/dev/null 2>&1; then
            semgrep scan --config p/default --json -o semgrep-report.json ${projectDir}/ || true
            echo 'Semgrep scan completed'
        else
            docker run --rm -v ${WORKSPACE}:/src returntocorp/semgrep semgrep scan --config p/default /src/sample-project/ || true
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
