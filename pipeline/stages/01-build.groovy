return {
    echo '=== Stage: Build ==='
    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }
    def projectDir = "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
    def ctr = env.CONTAINER_CMD ?: 'docker'
    def dockerHost = env.DOCKER_HOST ?: 'unix:///var/run/docker.sock'

    dir(projectDir) {
        services.each { service ->
            echo "Building image for ${service} (${ctr})..."
            sh """
                export DOCKER_HOST="${dockerHost}"
                ${ctr} build -t ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG} \
                    -t ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:latest \
                    ./${service}/
            """
        }
    }
    echo 'All images built successfully.'
}
