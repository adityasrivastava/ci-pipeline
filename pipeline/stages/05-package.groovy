return {
    echo '=== Stage: Package & Push ==='
    def services = (env.PROJECT_SERVICES ?: 'api').split(',').collect { it.trim() }.findAll { it }
    def ctr = env.CONTAINER_CMD ?: 'docker'

    withCredentials([string(credentialsId: 'docker-registry-token', variable: 'REGISTRY_TOKEN')]) {
        if (env.REGISTRY_TOKEN) {
            sh "echo \${REGISTRY_TOKEN} | ${ctr} login ${env.DOCKER_REGISTRY} -u ${env.DOCKER_REGISTRY_USER ?: 'token'} --password-stdin"
        }
    }

    services.each { service ->
        def image = "${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}"
        sh """
            ${ctr} tag ${image}:${env.IMAGE_TAG} ${image}:latest
            if [ -n "\${REGISTRY_TOKEN:-}" ]; then
                ${ctr} push ${image}:${env.IMAGE_TAG}
                ${ctr} push ${image}:latest
                echo "Pushed ${image}:${env.IMAGE_TAG}"
            else
                echo "Registry token not set - skipping push for ${image}"
            fi
        """
    }
}
