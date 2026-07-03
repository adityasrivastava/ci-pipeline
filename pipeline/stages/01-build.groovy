return {
    echo '=== Stage: Build ==='
    def services = ['api-users', 'api-products', 'ui']
    def projectDir = "${WORKSPACE}/sample-project"

    dir(projectDir) {
        services.each { service ->
            echo "Building Docker image for ${service}..."
            sh """
                docker build -t ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:${env.IMAGE_TAG} \
                    -t ${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}:latest \
                    ./${service}/
            """
        }
    }
    echo 'All images built successfully.'
}
