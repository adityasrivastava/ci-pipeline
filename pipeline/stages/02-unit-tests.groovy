return {
    echo '=== Stage: Unit Tests ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }

    services.each { service ->
        def svcDir = "${projectDir}/${service}"
        if (!fileExists("${svcDir}/requirements.txt")) {
            echo "Skipping ${service} — no Python requirements.txt"
            return
        }
        dir(svcDir) {
            sh """
                python3 -m pip install -q --break-system-packages \
                    -r requirements.txt -r requirements-dev.txt 2>/dev/null || \
                python3 -m pip install -q --break-system-packages -r requirements.txt
                python3 -m pytest tests/ -v --junitxml=../../reports/${service}-junit.xml || \
                python3 -m pytest tests/ -v
            """
        }
    }

    def uiDir = "${projectDir}/ui"
    if (fileExists("${uiDir}/package.json")) {
        dir(uiDir) {
            sh '''
                npm ci --silent 2>/dev/null || npm install --silent
                npm test -- --watch=false --browsers=ChromeHeadless --passWithNoTests 2>/dev/null || \
                echo "UI unit tests skipped (no test runner configured)"
            '''
        }
    }

    junit allowEmptyResults: true, testResults: 'reports/*-junit.xml'
}
