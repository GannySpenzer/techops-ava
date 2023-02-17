SHELL := /bin/bash

export ALPINE_VERSION=3.17
export AWS_CLI_VERSION=2.10.0
export ATMOS_VERSION=1.29.0
export PYTHON_VERSION=3.11.2
export TERRAFORM_VERSION=1.3.9
export DOCKER_IMAGE ?= atmos
export DOCKER_TAG ?= 1.0.0
export DOCKER_IMAGE_NAME ?= $(DOCKER_IMAGE):$(DOCKER_TAG)
export CONTAINER_NAME ?= local-atmos



all: init deps build run
	@exit 0

## Install dependencies (if any)
deps:
	@exit 0

## Build docker image
build:
	@docker build . --build-arg ALPINE_VERSION=${ALPINE_VERSION} \
	 				--build-arg TERRAFORM_VERSION=${TERRAFORM_VERSION} \
					--build-arg ATMOS_VERSION=${ATMOS_VERSION} \
					--build-arg AWS_CLI_VERSION=${AWS_CLI_VERSION}  \
					--build-arg PYTHON_VERSION=${PYTHON_VERSION} \
					-t ${DOCKER_IMAGE_NAME}

run:
	@docker run -it \
				--rm \
				--volume "$$PWD:/techops" \
				--volume ~/.aws:/.aws \
				-e AWS_CONFIG_FILE="/.aws/config" \
				-e AWS_SHARED_CREDENTIALS_FILE="/.aws/credentials" \
				--name $(CONTAINER_NAME) \
				${DOCKER_IMAGE_NAME};

assume-root:
	@echo source ./scripts/aws.sh "cicd-root"

assume-sandbox:
	@echo source ./scripts/aws.sh "cicd-sandbox"
	