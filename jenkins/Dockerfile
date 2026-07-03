FROM jenkins/jenkins:2.541.2-lts-jdk21

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    docker.io \
    curl \
    git \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --break-system-packages semgrep 2>/dev/null || pip3 install semgrep

USER jenkins

COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

COPY casc/jenkins.yml /var/jenkins_home/casc_configs/jenkins.yml

ENV CASC_JEN_CONFIG=/var/jenkins_home/casc_configs/jenkins.yml
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"

EXPOSE 8080 50000
