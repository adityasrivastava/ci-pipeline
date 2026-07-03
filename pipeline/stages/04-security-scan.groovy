return {
    echo '=== Stage: Security Scan ==='
    def projectDir = "${WORKSPACE}/sample-project"
    def services = ['api-users', 'api-products', 'ui']
    def severity = env.TRIVY_SEVERITY ?: 'HIGH,CRITICAL'

    services.each { service ->
        sh """
            if command -v trivy >/dev/null 2>&1; then
                trivy image --severity ${severity} --exit-code 0 \
                    ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG} || true
            else
                docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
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
