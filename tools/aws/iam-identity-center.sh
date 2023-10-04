#!/usr/bin/env bash

DEVELOPERS_YAML_PATH="./assets/okta-developers.yml"

users_count=$(cat $DEVELOPERS_YAML_PATH | yq '.Users | length')

for ((i=1; i<"$users_count"; i++ )); do 
    full_name=$(cat $DEVELOPERS_YAML_PATH | yq ".Users[$i].User")
    email=$(cat $DEVELOPERS_YAML_PATH | yq ".Users[$i].Login")
    first_name=$(echo "$full_name" | cut -d ' ' -f1)
    last_name=$(echo "$full_name" | cut -d ' ' -f2)

    aws identitystore create-user \
        --identity-store-id d-9067ab529b \
        --user-name "$email" \
        --name "Formatted=$full_name,FamilyName=$last_name,GivenName=$first_name" \
        --display-name "$full_name" \
        --emails "Value=$email, Type=string"  --profile colby-prod 2>&1 > /dev/null
done

