#!/usr/bin/env bash

SANDBOX_ROLE_ARN=arn:aws:iam::103447969327:role/cicd-sandbox
ROOT_ROLE_ARN=arn:aws:iam::503706709474:role/CICD

function assume_role(){
    local ROLE_NAME_ARG=$1
    local ROLE_ARN
    local TIMESTAMP

    TIMESTAMP=$(date +%Y%m%d%H%M%S)
    if [[ $ROLE_NAME_ARG == "cicd-sandbox" ]]; then
        ROLE_ARN="${SANDBOX_ROLE_ARN}"
    fi
    if [[ $ROLE_NAME_ARG == "cicd-root" ]]; then
        ROLE_ARN="${ROOT_ROLE_ARN}"
    fi
    
    OUT=$(aws sts assume-role --role-arn "${ROLE_ARN}" --duration-seconds 3600 --role-session-name "${ROLE_NAME_ARG}-${TIMESTAMP}" --profile "${ROLE_NAME_ARG}");\
    AWS_ACCESS_KEY_ID=$(echo "$OUT" | jq -r '.Credentials''.AccessKeyId');\
    AWS_SECRET_ACCESS_KEY=$(echo "$OUT" | jq -r '.Credentials''.SecretAccessKey');\
    AWS_SESSION_TOKEN=$(echo "$OUT" | jq -r '.Credentials''.SessionToken');

    export AWS_ACCESS_KEY_ID
    export AWS_SECRET_ACCESS_KEY
    export AWS_SESSION_TOKEN
}

assume_role "$@"


