return {
    echo '=== Stage: Smoke Tests ==='
    def apiUrl = env.E2E_API_URL ?: env.E2E_API_USERS_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    def baseUrl = env.PROD_URL ?: env.STAGING_URL ?: env.E2E_BASE_URL
    def usersUrl = env.E2E_API_USERS_URL
    def productsUrl = env.E2E_API_PRODUCTS_URL

    if (usersUrl && productsUrl) {
        sh """
            curl -sf ${baseUrl ?: 'http://localhost:4200'}/ | head -c 200 || true
            curl -sf ${usersUrl}/health
            curl -sf ${productsUrl}/health
            curl -sf ${usersUrl}/api/users
            curl -sf ${productsUrl}/api/products
            echo 'Smoke tests passed'
        """
    } else {
        sh """
            curl -sf ${apiUrl}/health
            curl -sf ${apiUrl}/api/items
            echo 'Smoke tests passed'
        """
    }
}
