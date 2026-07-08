return {
    echo '=== Stage: E2E Tests (Playwright) ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}/ui"
    def baseUrl = env.E2E_BASE_URL ?: 'http://localhost:4200'

    dir(projectDir) {
        sh """
            npm ci --silent 2>/dev/null || npm install --silent
            npx playwright install chromium --with-deps 2>/dev/null || npx playwright install chromium
            E2E_BASE_URL=${baseUrl} npx playwright test --reporter=list
        """
    }
}
