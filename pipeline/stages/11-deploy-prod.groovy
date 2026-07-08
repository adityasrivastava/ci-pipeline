return {
    echo '=== Stage: Deploy Prod ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def composeProject = "${env.PROJECT_NAME ?: 'demo-project'}-prod"
    def ctr = env.CONTAINER_CMD ?: 'docker'

    input message: 'Deploy to production?', ok: 'Deploy', submitterParameter: 'APPROVER'

    dir(projectDir) {
        sh """
            export COMPOSE_PROJECT_NAME=${composeProject}
            ${ctr} compose -f docker-compose.yml -p ${composeProject} down --remove-orphans 2>/dev/null || true
            ${ctr} compose -f docker-compose.yml -p ${composeProject} up -d --build
            sleep 5
            ${ctr} compose -p ${composeProject} ps
        """
    }

    env.PROD_URL = env.E2E_API_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    echo "Deployed to production by ${env.APPROVER ?: 'pipeline'}: ${env.PROD_URL}"
}
