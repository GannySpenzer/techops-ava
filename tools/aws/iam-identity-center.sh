#!/usr/bin/env bash
# requires okta token to be exported as OKTA_TOKEN see https://developer.okta.com/docs/guides/create-an-api-token/main/.  Expires after 30 days.
# 
#   This script exports users from an Okta group and adds them as a user in IAM Identity Center.  It does not add them to a IIC group.
#   Example usage ./iam-identity-center.sh "<okta group name>" "<aws-sso-profile-name>"
#   ./iam-identity-center.sh "Developers" "cchenard-prod"
#

OKTA_DOMAIN="operix.okta.com"
AWS_USER_PROFILE=""

function get_okta_group_id() {
    group_name=$1
    curl -sS -X GET \
    -H "Accept: application/json" \
    -H "Content-Type: application/json" \
    -H "Authorization: SSWS ${OKTA_TOKEN}" \
    "https://${OKTA_DOMAIN}/api/v1/groups?limit=200" | \
    jq --arg group_name "$group_name" '.[] | {id,profile} | select(.profile.name == $group_name) | {id} | .id' | tr -d '"'
}

function get_group_members() {
    group_id=$1
    curl -sS -X GET \
    -H "Accept: application/json" \
    -H "Content-Type: application/json" \
    -H "Authorization: SSWS ${OKTA_TOKEN}" \
    "https://${OKTA_DOMAIN}/api/v1/groups/${group_id}/users?limit=200" | yq .
}


function add_users_to_aws() {
    members_yaml=$1
    users_count=$(echo "$members_yaml" | yq length)

    for ((i=1; i<"$users_count"; i++ )); do
        email=$(echo "$members_yaml"  | yq ".[$i].profile.email")
        first_name=$(echo "$members_yaml"  | yq ".[$i].profile.firstName")
        last_name=$(echo "$members_yaml" | yq ".[$i].profile.lastName")
        full_name="$first_name $last_name"
  
        # shellcheck disable=SC2069
        aws identitystore create-user \
            --identity-store-id d-9067ab529b \
            --user-name "$email" \
            --name "Formatted=\"$full_name\",FamilyName=$last_name,GivenName=$first_name" \
            --display-name "$full_name" \
            --emails "Value=$email, Type=string"  --profile "$AWS_USER_PROFILE" 2>&1 > /dev/null
        echo
    done
}

main() {
    group_name="$1"
    AWS_USER_PROFILE="$2"
    group_id=$(get_okta_group_id "$group_name")
    members_yaml=$(get_group_members "$group_id")

    add_users_to_aws "$members_yaml"
}

main "$@"
