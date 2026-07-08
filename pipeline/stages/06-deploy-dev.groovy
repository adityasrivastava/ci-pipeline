return {
    echo '=== Stage: Deploy Dev ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def composeProject = "${env.PROJECT_NAME ?: 'demo-project'}-dev"
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'

    dir(projectDir) {
        sh """
            export DOCKER_HOST="${dockerHost}"
            export COMPOSE_PROJECT_NAME=${composeProject}
            ${ctr} compose -f docker-compose.yml down --remove-orphans 2>/dev/null || true
            ${ctr} compose -f docker-compose.yml up -d --build
            sleep 5
            ${ctr} compose ps
        """
    }

    env.DEPLOY_URL = env.E2E_API_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    echo "Deployed to dev environment: ${env.DEPLOY_URL}"
}
