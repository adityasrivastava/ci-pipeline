return {
    echo '=== Stage: Deploy Staging ==='
    def projectDir = "${WORKSPACE}/sample-project"

    dir(projectDir) {
        sh '''
            export COMPOSE_PROJECT_NAME=sample-staging
            docker compose -f docker-compose.yml -p sample-staging down --remove-orphans 2>/dev/null || true
            docker compose -f docker-compose.yml -p sample-staging up -d --build
            sleep 10
            docker compose -p sample-staging ps
        '''
    }

    env.STAGING_URL = "http://localhost:${env.UI_PORT ?: '4200'}"
    echo "Deployed to staging: ${env.STAGING_URL}"
}
