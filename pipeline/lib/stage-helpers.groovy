// Shared helpers for pipeline stages — reads project context from env vars
// set by the Load Configuration stage in Jenkinsfile.

def getProjectDir() {
    return "${WORKSPACE}/${env.PROJECT_ROOT_DIR ?: 'demo-project'}"
}

def getServices() {
    def raw = env.PROJECT_SERVICES ?: 'api'
    return raw.split(',').collect { it.trim() }.findAll { it }
}

def getApiUrl() {
    return env.E2E_API_URL ?: env.E2E_API_USERS_URL ?: "http://localhost:${env.API_PORT ?: '8080'}"
}

return this
