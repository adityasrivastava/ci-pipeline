return {
    echo '=== Stage: Security Scan ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }
    def severity = env.TRIVY_SEVERITY ?: 'HIGH,CRITICAL'
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def sock = env.CONTAINER_SOCK ?: '/var/run/docker.sock'

    services.each { service ->
        sh """
            if command -v trivy >/dev/null 2>&1; then
                trivy image --severity ${severity} --exit-code 0 \
                    ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG} || true
            else
                ${ctr} run --rm -v ${sock}:/var/run/docker.sock \
                    aquasec/trivy image --severity ${severity} --exit-code 0 \
                    ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG} || true
            fi
        """
    }

    dir(projectDir) {
        sh '''
            if command -v semgrep >/dev/null 2>&1; then
                semgrep scan --config p/security-audit . || true
            fi
        '''
    }

    echo 'Security scan completed. Review reports for findings.'
}
