return {
    if ((env.PROJECT_TESTS_ENABLED ?: 'true') != 'true') {
        echo '=== Stage: Unit Tests — skipped (project.tests.enabled: false) ==='
        return
    }

    echo '=== Stage: Unit Tests ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'
    def inDockerfile = (env.RUN_TESTS_IN_DOCKERFILE ?: 'true') == 'true'

    sh "mkdir -p '${WORKSPACE}/reports'"

    if (inDockerfile) {
        echo '[unit-test] Mode: run tests inside built container (language-agnostic)'

        services.each { service ->
            def image = "${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG}"
            def svcDir = "${projectDir}/${service}"
            def custom = env.UNIT_TEST_DOCKER_CMD?.trim()

            echo "[unit-test] START ${service} — image ${image}"

            def status
            if (custom) {
                def cmd = custom.replace('SERVICE', service)
                    .replace('--junitxml=/reports/', '--junitxml=/tmp/')
                status = sh(
                    script: """
                        set -e
                        export DOCKER_HOST="${dockerHost}"
                        ${ctr} run --rm '${image}' sh -c ${shellQuote(cmd)}
                    """,
                    returnStatus: true
                )
            } else if (fileExists("${svcDir}/requirements.txt")) {
                status = sh(
                    script: """
                        set -e
                        export DOCKER_HOST="${dockerHost}"
                        ${ctr} run --rm '${image}' \
                            python -m pytest tests/ -v --tb=short
                    """,
                    returnStatus: true
                )
            } else if (fileExists("${svcDir}/package.json")) {
                status = sh(
                    script: """
                        set -e
                        export DOCKER_HOST="${dockerHost}"
                        ${ctr} run --rm '${image}' npm test -- --watch=false --passWithNoTests
                    """,
                    returnStatus: true
                )
            } else if (fileExists("${svcDir}/go.mod")) {
                status = sh(
                    script: """
                        set -e
                        export DOCKER_HOST="${dockerHost}"
                        ${ctr} run --rm '${image}' go test ./...
                    """,
                    returnStatus: true
                )
            } else {
                error("No unit test command for ${service}. Set stages.unit_tests.docker_command in pipeline.config.yml")
            }

            if (status != 0) {
                echo "[unit-test] FAILED ${service}"
                error("Unit tests failed for ${service}")
            }
            echo "[unit-test] PASSED ${service}"
        }
    } else {
        echo '[unit-test] Mode: legacy host-side pytest/Jest on Jenkins agent'

        services.each { service ->
            def svcDir = "${projectDir}/${service}"
            if (!fileExists("${svcDir}/requirements.txt")) {
                echo "Skipping ${service} — no Python requirements.txt"
                return
            }
            dir(svcDir) {
                sh """
                    set -e
                    echo "[unit-test] START ${service} (host)"
                    python3 -m pip install -q --break-system-packages \
                        -r requirements.txt -r requirements-dev.txt 2>/dev/null || \
                    python3 -m pip install -q --break-system-packages -r requirements.txt
                    python3 -m pytest tests/ -v --tb=short --junitxml=../../reports/${service}-junit.xml
                    echo "[unit-test] PASSED ${service}"
                """
            }
        }

        def uiDir = "${projectDir}/ui"
        if (fileExists("${uiDir}/package.json")) {
            dir(uiDir) {
                sh '''
                    set -e
                    echo "[unit-test] START ui (host Jest)"
                    npm ci --silent 2>/dev/null || npm install --silent
                    npm test -- --watch=false --browsers=ChromeHeadless --passWithNoTests
                    echo "[unit-test] PASSED ui"
                '''
            }
        }
    }

    junit allowEmptyResults: true, testResults: 'reports/*-junit.xml'
    echo '[unit-test] All unit tests completed successfully.'
}

def shellQuote(String cmd) {
    return "'" + cmd.replace("'", "'\"'\"'") + "'"
}
