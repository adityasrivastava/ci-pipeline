return {
    echo '=== Stage: Deploy Dev ==='
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def composeProject = "${env.PROJECT_NAME ?: 'demo-project'}-dev"
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'
    def registry = env.DOCKER_REGISTRY ?: 'ghcr.io/myorg'
    def projectName = env.PROJECT_NAME ?: 'demo-project'
    def imageTag = env.IMAGE_TAG ?: 'latest'
    def services = env.PROJECT_SERVICES ?: 'api'
    def deployScript = "${WORKSPACE}/scripts/lib/compose-deploy.sh"

    if (!fileExists(deployScript)) {
        error "Missing deploy helper: ${deployScript}"
    }

    sh """
        bash '${deployScript}' \\
            '${projectDir}' \\
            '${composeProject}' \\
            '${ctr}' \\
            '${dockerHost}' \\
            '${registry}' \\
            '${projectName}' \\
            '${imageTag}' \\
            '${services}'
    """

    env.DEPLOY_URL = env.E2E_API_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
    echo "Deployed to dev environment: ${env.DEPLOY_URL}"
}
