return {
    echo '=== Stage: Package & Push ==='
    def services = ['api-users', 'api-products', 'ui']

    withCredentials([string(credentialsId: 'docker-registry-token', variable: 'REGISTRY_TOKEN')]) {
        if (env.REGISTRY_TOKEN) {
            sh "echo \${REGISTRY_TOKEN} | docker login ${env.DOCKER_REGISTRY} -u ${env.DOCKER_REGISTRY_USER ?: 'token'} --password-stdin"
        }
    }

    services.each { service ->
        def image = "${env.DOCKER_REGISTRY}/${env.PROJECT_NAME}-${service}"
        sh """
            docker tag ${image}:${env.IMAGE_TAG} ${image}:latest
            if [ -n "\${REGISTRY_TOKEN:-}" ]; then
                docker push ${image}:${env.IMAGE_TAG}
                docker push ${image}:latest
                echo "Pushed ${image}:${env.IMAGE_TAG}"
            else
                echo "Registry token not set - skipping push for ${image}"
            fi
        """
    }
}
