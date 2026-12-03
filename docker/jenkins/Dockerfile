FROM jenkins/jenkins:lts-jdk17

USER root
ARG DOCKER_CLI_VERSION=27.5.1

RUN curl -fsSL "https://download.docker.com/linux/static/stable/x86_64/docker-${DOCKER_CLI_VERSION}.tgz" -o /tmp/docker.tgz \
    && tar -xzf /tmp/docker.tgz --strip-components=1 -C /usr/local/bin docker/docker \
    && rm -f /tmp/docker.tgz \
    && chmod +x /usr/local/bin/docker

USER jenkins