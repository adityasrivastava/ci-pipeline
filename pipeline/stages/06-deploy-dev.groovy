return {
    echo '=== Stage: Deploy Dev ==='
    def projectDir = "${WORKSPACE}/sample-project"

    dir(projectDir) {
        sh '''
            export COMPOSE_PROJECT_NAME=sample-dev
            docker compose -f docker-compose.yml down --remove-orphans 2>/dev/null || true
            docker compose -f docker-compose.yml up -d --build
            sleep 10
            docker compose ps
        '''
    }

    env.DEPLOY_URL = "http://localhost:${env.UI_PORT ?: '4200'}"
    echo "Deployed to dev environment: ${env.DEPLOY_URL}"
}
