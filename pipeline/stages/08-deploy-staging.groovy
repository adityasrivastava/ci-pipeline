return {
    echo '=== Stage: Deploy Staging ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def composeProject = "${env.PROJECT_NAME ?: 'demo-project'}-staging"
    def ctr = env.CONTAINER_CMD ?: 'docker'

    dir(projectDir) {
        sh """
            export COMPOSE_PROJECT_NAME=${composeProject}
            ${ctr} compose -f docker-compose.yml -p ${composeProject} down --remove-orphans 2>/dev/null || true
            ${ctr} compose -f docker-compose.yml -p ${composeProject} up -d --build
            sleep 5
            ${ctr} compose -p ${composeProject} ps
        """
    }

    env.STAGING_URL = env.E2E_API_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    echo "Deployed to staging: ${env.STAGING_URL}"
}
