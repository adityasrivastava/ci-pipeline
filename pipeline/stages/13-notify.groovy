return {
    echo '=== Stage: Notify ==='
    def status = currentBuild.currentResult ?: 'UNKNOWN'
    def color = status == 'SUCCESS' ? 'good' : 'danger'
    def message = "Pipeline ${env.JOB_NAME} #${env.BUILD_NUMBER} - ${status}\nCommit: ${env.GIT_COMMIT_SHORT ?: 'N/A'}"

  withCredentials([string(credentialsId: 'slack-webhook', variable: 'SLACK_WEBHOOK')]) {
        if (env.SLACK_WEBHOOK) {
            sh """
                curl -s -X POST -H 'Content-type: application/json' \
                    --data '{"text":"${message}"}' \
                    "\${SLACK_WEBHOOK}" || true
            """
        } else {
            echo "Slack webhook not configured. Status: ${status}"
        }
    }

    echo "Notification sent for build ${env.BUILD_NUMBER}: ${status}"
}
