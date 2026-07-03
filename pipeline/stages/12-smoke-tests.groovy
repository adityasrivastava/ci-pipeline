return {
    echo '=== Stage: Smoke Tests ==='
    def baseUrl = env.PROD_URL ?: env.STAGING_URL ?: env.E2E_BASE_URL ?: 'http://localhost:4200'
    def usersUrl = env.E2E_API_USERS_URL ?: 'http://localhost:8001'
    def productsUrl = env.E2E_API_PRODUCTS_URL ?: 'http://localhost:8002'

    sh """
        curl -sf ${baseUrl}/ | head -c 200
        curl -sf ${usersUrl}/health
        curl -sf ${productsUrl}/health
        curl -sf ${usersUrl}/api/users
        curl -sf ${productsUrl}/api/products
        echo 'Smoke tests passed'
    """
}
