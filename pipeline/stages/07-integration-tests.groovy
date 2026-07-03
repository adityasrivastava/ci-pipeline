return {
    echo '=== Stage: Integration Tests ==='
    def usersUrl = env.E2E_API_USERS_URL ?: 'http://localhost:8001'
    def productsUrl = env.E2E_API_PRODUCTS_URL ?: 'http://localhost:8002'

    sh """
        echo 'Waiting for APIs to be ready...'
        for i in \$(seq 1 30); do
            if curl -sf ${usersUrl}/health >/dev/null 2>&1 && curl -sf ${productsUrl}/health >/dev/null 2>&1; then
                echo 'APIs are ready'
                break
            fi
            sleep 2
        done

        curl -sf ${usersUrl}/health | grep -q 'ok' || curl -sf ${usersUrl}/health
        curl -sf ${productsUrl}/health | grep -q 'ok' || curl -sf ${productsUrl}/health
        curl -sf ${usersUrl}/api/users
        curl -sf ${productsUrl}/api/products
        echo 'Integration tests passed'
    """
}
