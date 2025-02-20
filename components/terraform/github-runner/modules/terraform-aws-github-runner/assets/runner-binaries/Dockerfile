FROM alpine:latest as package

WORKDIR /tmp/runner-binaries

RUN apk add --no-cache curl

ENV RUNNER_RELEASE_ARTIFACT_BASE_URL=https://github.com/github-aws-runners/terraform-aws-github-runner/releases/tag/
ARG RUNNER_VERSION=6.2.3

RUN curl -L "${RUNNER_RELEASE_ARTIFACT_BASE_URL}/v${RUNNER_VERSION}/runner-binaries-syncer.zip" -o runner-binaries-syncer.zip && \
    curl -L "${RUNNER_RELEASE_ARTIFACT_BASE_URL}/v${RUNNER_VERSION}/runners.zip" -o runners.zip && \
    curl -L "${RUNNER_RELEASE_ARTIFACT_BASE_URL}/v${RUNNER_VERSION}/webhook.zip" -o webhook.zip
