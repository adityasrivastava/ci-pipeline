FROM jenkins/jenkins:2.541.2-lts-jdk21

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    docker-cli \
    curl \
    git \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# docker compose v2 plugin (apt package often unavailable on jenkins base image)
RUN mkdir -p /usr/local/lib/docker/cli-plugins \
    && case "$(dpkg --print-architecture)" in \
        arm64) COMPOSE_ARCH=aarch64 ;; \
        amd64) COMPOSE_ARCH=x86_64 ;; \
        *) COMPOSE_ARCH="$(dpkg --print-architecture)" ;; \
       esac \
    && curl -fsSL "https://github.com/docker/compose/releases/download/v2.32.4/docker-compose-linux-${COMPOSE_ARCH}" \
        -o /usr/local/lib/docker/cli-plugins/docker-compose \
    && chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --break-system-packages semgrep 2>/dev/null || pip3 install semgrep

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER jenkins

COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

COPY casc/jenkins.yml /var/jenkins_home/casc_configs/jenkins.yml

ENV CASC_JEN_CONFIG=/var/jenkins_home/casc_configs/jenkins.yml
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"

EXPOSE 8080 50000

USER root
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
