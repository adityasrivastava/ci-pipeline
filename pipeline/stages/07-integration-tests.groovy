return {
    echo '=== Stage: Integration Tests ==='
    def apiUrl = env.E2E_API_URL ?: env.E2E_API_USERS_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    def usersUrl = env.E2E_API_USERS_URL
    def productsUrl = env.E2E_API_PRODUCTS_URL

    if (usersUrl && productsUrl) {
        sh """
            echo 'Waiting for APIs to be ready...'
            for i in \$(seq 1 30); do
                if curl -sf ${usersUrl}/health >/dev/null 2>&1 && curl -sf ${productsUrl}/health >/dev/null 2>&1; then
                    echo 'APIs are ready'
                    break
                fi
                sleep 2
            done
            curl -sf ${usersUrl}/health
            curl -sf ${productsUrl}/health
            curl -sf ${usersUrl}/api/users
            curl -sf ${productsUrl}/api/products
            echo 'Integration tests passed'
        """
    } else {
        sh """
            echo 'Waiting for API to be ready...'
            for i in \$(seq 1 15); do
                if curl -sf ${apiUrl}/health >/dev/null 2>&1; then
                    echo 'API is ready'
                    break
                fi
                sleep 2
            done
            curl -sf ${apiUrl}/health
            curl -sf ${apiUrl}/api/items
            echo 'Integration tests passed'
        """
    }
}
