SHELL := /bin/bash

export UBUNTU_VERSION=22.04
export ALPINE_VERSION=3.17
export AWS_CLI_VERSION=2.17.65
export ATMOS_VERSION=1.45.3
export PYTHON_VERSION=3.11.2
export TERRAFORM_VERSION=1.9.5
export PACKER_VERSION=1.11.2
export DOCKER_IMAGE ?= atmos
export DOCKER_TAG ?= 1.0.0
export DOCKER_IMAGE_NAME ?= $(DOCKER_IMAGE):$(DOCKER_TAG)
export CONTAINER_NAME ?= local-atmos
export USR_HOME_DIR ?= /home/cicd


all: deps build run
	@exit 0

## Install dependencies (if any)
deps:
	@exit 0

## Build docker alpine image
build_alpine:
	@docker build . -f Dockerfile_alpine \
					--build-arg ALPINE_VERSION=${ALPINE_VERSION} \
	 				--build-arg TERRAFORM_VERSION=${TERRAFORM_VERSION} \
					--build-arg PACKER_VERSION=${PACKER_VERSION} \
					--build-arg ATMOS_VERSION=${ATMOS_VERSION} \
					--build-arg AWS_CLI_VERSION=${AWS_CLI_VERSION} \
					--build-arg PYTHON_VERSION=${PYTHON_VERSION} \
					-t ${DOCKER_IMAGE_NAME}

## Build docker ubuntu image
build_ubuntu_arm:
	@docker build . -f Dockerfile_ubuntu_arm64\
					--build-arg UBUNTU_VERSION=${UBUNTU_VERSION} \
	 				--build-arg TERRAFORM_VERSION=${TERRAFORM_VERSION} \
					--build-arg PACKER_VERSION=${PACKER_VERSION} \
					--build-arg ATMOS_VERSION=${ATMOS_VERSION} \
					--build-arg AWS_CLI_VERSION=${AWS_CLI_VERSION} \
					-t "${DOCKER_IMAGE_NAME}_arm"


build_ubuntu_x86:
	@docker build . -f Dockerfile_ubuntu_x86 \
					--build-arg UBUNTU_VERSION=${UBUNTU_VERSION} \
	 				--build-arg TERRAFORM_VERSION=${TERRAFORM_VERSION} \
					--build-arg PACKER_VERSION=${PACKER_VERSION} \
					--build-arg ATMOS_VERSION=${ATMOS_VERSION} \
					--build-arg AWS_CLI_VERSION=${AWS_CLI_VERSION} \
					-t "${DOCKER_IMAGE_NAME}_x86"
## Builds default docker image (ubuntu)
builda:
	@make build_ubuntu_arm

buildi:
	@make build_ubuntu_x86

# Clean up all Docker images related to this project
clean:
	@docker images --format "{{.Repository}}:{{.Tag}}" | grep "$(DOCKER_IMAGE)" | xargs -r docker rmi -f
	@echo "Cleaned up all Docker images related to $(DOCKER_IMAGE)."


TEMPLATE_DIR := components/terraform/template
NEW_DIR := components/terraform

component:
	@read -p "Enter component name: " name; \
	if [ -d $(NEW_DIR)/$$name ]; then \
		echo "Error: Directory $(NEW_DIR)/$$name already exists!"; \
	else \
		cp -r $(TEMPLATE_DIR) $(NEW_DIR)/$$name && echo "Component created at $(NEW_DIR)/$$name"; \
	fi


# runi:
# 	@docker run -it \
# 				--rm \
# 				# -v "$$PWD:$(USR_HOME_DIR)/techops" \
# 				# -v ~/.aws:$(USR_HOME_DIR)/.aws \
# 				-v "$$PWD:/techops" \
# 				-v ~/.aws:/.aws \
# 				-v /var/run/docker.sock:/var/run/docker.sock \
# 				-v "$$PWD/tools/general/profiles/.bashrc:$(USR_HOME_DIR)/.bashrc" \
# 				-e AWS_CONFIG_FILE="$(USR_HOME_DIR)/.aws/config" \
# 				-e AWS_SHARED_CREDENTIALS_FILE="$(USR_HOME_DIR)/.aws/credentials" \
# 				-e AWS_ACCESS_KEY_ID \
# 				-e AWS_SECRET_ACCESS_KEY \
# 				-e AWS_SESSION_TOKEN \
# 				-e AWS_DEFAULT_REGION \
# 				-w "/techops" \
# 				# -w "$(USR_HOME_DIR)/techops" \
# 				--name $(CONTAINER_NAME) \
# 				"${DOCKER_IMAGE_NAME}_x86";

runi:
	@docker run -it \
				--rm \
				-v "$$PWD:/root/techops" \
				-v ~/.aws:/root/.aws \
				-v /var/run/docker.sock:/var/run/docker.sock \
				-v "$$PWD/tools/general/profiles/.bashrc:/root/.bashrc" \
				-e AWS_CONFIG_FILE="/root/.aws/config" \
				-e AWS_SHARED_CREDENTIALS_FILE="/root/.aws/credentials" \
				-e AWS_ACCESS_KEY_ID \
				-e AWS_SECRET_ACCESS_KEY \
				-e AWS_SESSION_TOKEN \
				-e AWS_DEFAULT_REGION \
				-w "/root/techops" \
				--name $(CONTAINER_NAME) \
				"${DOCKER_IMAGE_NAME}_x86";

runa:
	@docker run -it \
				--rm \
				-v "$$PWD:$(USR_HOME_DIR)/techops" \
				-v ~/.aws:$(USR_HOME_DIR)/.aws \
				-v /var/run/docker.sock:/var/run/docker.sock \
				-v "$$PWD/tools/general/profiles/.bashrc:$(USR_HOME_DIR)/.bashrc" \
				-e AWS_CONFIG_FILE="/.aws/config" \
				-e AWS_SHARED_CREDENTIALS_FILE="$(USR_HOME_DIR)/.aws/credentials" \
				-w "$(USR_HOME_DIR)/techops" \
				--name $(CONTAINER_NAME) \
				"${DOCKER_IMAGE_NAME}_arm";


