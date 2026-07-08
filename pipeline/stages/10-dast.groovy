return {
    echo '=== Stage: DAST (OWASP ZAP) ==='
    def targetUrl = env.STAGING_URL ?: env.E2E_BASE_URL ?: 'http://localhost:4200'
    def ctr = env.CONTAINER_CMD ?: 'docker'

    sh """
        ${ctr} run --rm --network host \
            -v ${WORKSPACE}/reports:/zap/wrk:rw \
            ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
            -t ${targetUrl} \
            -r dast-report.html \
            -I || true
        echo 'DAST scan completed. Review reports/dast-report.html'
    """
}
