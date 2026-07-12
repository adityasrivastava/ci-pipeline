return {
    def testsEnabled = (env.PROJECT_TESTS_ENABLED ?: 'true') == 'true'
    def runInDockerfile = (env.RUN_TESTS_IN_DOCKERFILE ?: 'true') == 'true'

    if (testsEnabled && runInDockerfile) {
        echo '=== Stage: Build (Dockerfile RUN gates on unit tests) ==='
    } else {
        echo '=== Stage: Build (tests disabled — no Dockerfile test gate expected) ==='
    }

    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'

    dir(projectDir) {
        services.each { service ->
            if (testsEnabled && runInDockerfile) {
                echo "[build] Service: ${service} — tests run in Dockerfile RUN step"
            } else {
                echo "[build] Service: ${service} — building image only (tests disabled)"
            }
            def imageTag = "${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG}"
            def imageLatest = "${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:latest"

            def successMsg = (testsEnabled && runInDockerfile)
                ? "image tagged; unit tests passed in Dockerfile"
                : "image tagged (tests skipped)"

            def failMsg = (testsEnabled && runInDockerfile)
                ? "Dockerfile build or unit-test RUN step returned non-zero"
                : "Dockerfile build failed"

            def status = sh(
                script: """
                    set -e
                    export DOCKER_HOST="${dockerHost}"
                    echo "[build] START ${service} at \$(date -u +%Y-%m-%dT%H:%M:%SZ)"
                    ${ctr} build \\
                        -t ${imageTag} \\
                        -t ${imageLatest} \\
                        ./${service}/
                    echo "[build] SUCCESS ${service} at \$(date -u +%Y-%m-%dT%H:%M:%SZ) — ${successMsg}"
                """,
                returnStatus: true
            )

            if (status != 0) {
                echo "[build] FAILED ${service} — ${failMsg}"
                error("Build failed for ${service} (see console log above)")
            }
        }
    }
    echo testsEnabled && runInDockerfile
        ? '[build] All services built; unit tests passed during image build.'
        : '[build] All services built successfully (tests disabled).'
}
