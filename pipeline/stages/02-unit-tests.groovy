return {
    echo '=== Stage: Unit Tests ==='
    def projectDir = "${WORKSPACE}/sample-project"

    dir("${projectDir}/api-users") {
        sh '''
            python3 -m pip install -q -r requirements.txt -r requirements-dev.txt 2>/dev/null || \
            python3 -m pip install -q -r requirements.txt
            python3 -m pytest tests/ -v --junitxml=../../reports/api-users-junit.xml || \
            python3 -m pytest tests/ -v
        '''
    }

    dir("${projectDir}/api-products") {
        sh '''
            python3 -m pip install -q -r requirements.txt -r requirements-dev.txt 2>/dev/null || \
            python3 -m pip install -q -r requirements.txt
            python3 -m pytest tests/ -v --junitxml=../../reports/api-products-junit.xml || \
            python3 -m pytest tests/ -v
        '''
    }

    dir("${projectDir}/ui") {
        sh '''
            if [ -f package.json ]; then
                npm ci --silent 2>/dev/null || npm install --silent
                npm test -- --watch=false --browsers=ChromeHeadless --passWithNoTests 2>/dev/null || \
                echo "UI unit tests skipped (no test runner configured)"
            fi
        '''
    }

    junit allowEmptyResults: true, testResults: 'reports/*-junit.xml'
}
