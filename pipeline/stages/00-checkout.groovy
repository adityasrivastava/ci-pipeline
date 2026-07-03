return {
    echo '=== Stage: Checkout ==='
    checkout scm
    sh 'git rev-parse HEAD > .git-commit'
    env.GIT_COMMIT_SHORT = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
    echo "Checked out commit: ${env.GIT_COMMIT_SHORT}"
}
