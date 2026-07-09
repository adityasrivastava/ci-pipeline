# Jenkins Docker Setup

> **Canonical reference:** [docs/STARTUP-GUIDE.md](../../docs/STARTUP-GUIDE.md)

## Local Docker Jenkins

```bash
cp config/.env.example config/.env
./pipeline.sh setup
# or
./pipeline.sh jenkins up
```

Open http://localhost:8080 — credentials from `config/.env`.

## Existing Jenkins

```bash
# config/.env
JENKINS_MODE=existing
JENKINS_URL=https://jenkins.example.com
JENKINS_AGENT_SECRET=<secret>

./pipeline.sh jenkins existing
```

Files: `jenkins/docker-compose.yml`, `jenkins/Dockerfile`, `jenkins/casc/jenkins.yml`
