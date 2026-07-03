return {
    echo '=== Stage: Deploy Prod ==='
    def projectDir = "${WORKSPACE}/sample-project"

    input message: 'Deploy to production?', ok: 'Deploy', submitterParameter: 'APPROVER'

    dir(projectDir) {
        sh '''
            export COMPOSE_PROJECT_NAME=sample-prod
            docker compose -f docker-compose.yml -p sample-prod down --remove-orphans 2>/dev/null || true
            docker compose -f docker-compose.yml -p sample-prod up -d --build
            sleep 10
            docker compose -p sample-prod ps
        '''
    }

    env.PROD_URL = "http://localhost:${env.UI_PORT ?: '4200'}"
    echo "Deployed to production by ${env.APPROVER ?: 'pipeline'}: ${env.PROD_URL}"
}
