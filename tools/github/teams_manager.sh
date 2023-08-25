#!/usr/bin/env bash
set -o nounset
set -o errexit
set -o pipefail
ORG="ifscore"
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
ROOT_DIR=$(cd "$SCRIPT_DIR" && cd ../.. && pwd )

authorize_connection_curl() {
    response="$(curl --write-out '%{http_code}' --silent --output /dev/null --request GET \
         --url "https://api.github.com/octocat" \
         --header "Authorization: Bearer ${GH_TOKEN}" \
         --header "X-GitHub-Api-Version: 2022-11-28")"
    if [[ $response -ne 200 ]]; then
        echo "Error: Failed to validate with given access token. Received response code: $response" 1>&2
        exit_invalid
    fi
    echo "Successfully validated access token"
}

add_user_curl() {
    local role
    role="$1"
    curl -sL \
         -X PUT \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/memberships/$user" \
         -d "{\"role\":\"$role\"}" > /dev/null
}

update_repo_role_curl() {
    local repo
    repo="$1"
    curl -sL \
         -X PUT \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/repos/$ORG/$repo" \
         -d "{\"permission\":\"$ROLE\"}" > /dev/null
}

create_team_curl() {
    curl -sL \
        -X POST \
        -H "Accept: application/vnd.github+json" \
        -H "Authorization: Bearer ${GH_TOKEN}"\
        -H "X-GitHub-Api-Version: 2022-11-28" \
        "https://api.github.com/orgs/$ORG/teams" \
        -d "{\"name\":\"$TEAM_SLUG\",\"description\":\"$DESCRIPTION\",\
        \"notification_setting\":\"notifications_enabled\",\"privacy\":\"closed\",\
        \"maintainers\":[$MAINTAINERS],\"repo_names\":[$REPO_STR]}" > /dev/null
}

update_team_curl() {
    curl -sL \
         -X PATCH \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG" \
         -d "{\"name\":\"$TEAM_SLUG\",\"description\":\"$DESCRIPTION\",\
        \"notification_setting\":\"notifications_enabled\",\"privacy\":\"closed\",\
        \"maintainers\":[$MAINTAINERS],\"repo_names\":[$REPO_STR]}" > /dev/null
}

remove_user_curl() {
    user="$1"
    curl -sL \
         -X DELETE \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/memberships/$user"
}

delete_team_curl() {
    local team_slug
    team_slug="$1"
    curl -sL \
         -X DELETE \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$team_slug"
}

remove_repo_curl() {
    local repo
    repo="$1"
    curl -sL \
         -X DELETE \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/repos/$ORG/$repo"
}

get_team_info_from_yaml() {

    DESCRIPTION="$(echo "$YAML_CONTENTS" | yq ".team.$TEAM_SLUG.description")"
    ROLE="$(echo "$YAML_CONTENTS" | yq ".team.$TEAM_SLUG.role")"
    if [[ "$ROLE" == "read" ]]; then
        ROLE="pull"
    elif [[ "$ROLE" == "write" ]]; then
        ROLE="push"
    fi
    # Read all the repositories for a team from the yaml file into an array
    IFS=' ' read -r -a REPO_ARR <<< "$(echo "$YAML_CONTENTS" | yq ".team.$TEAM_SLUG.repos" | tr -d '\n' | sed 's+- + +g')"
    # Read all the users for a team from the yaml file into an array
    IFS=' ' read -r -a USERS_ARR <<< "$(echo "$YAML_CONTENTS" | yq ".team.$TEAM_SLUG.users" | tr -d '\n' | sed 's+- + +g')"
    
    num_repos=${#REPO_ARR[@]}
    REPO_STR=""
    for (( i=0; i<num_repos; i++ ))
    do 
        REPO_STR+="\"$ORG/${REPO_ARR[$i]}\", "
    done
    #shellcheck disable=SC2001
    REPO_STR="$(echo "$REPO_STR" | sed 's/, $//')"
}

add_users() {

    GH_USERS="$(curl -sL \
         -H "Accept: application/vnd.github+json" \
         -H "Authorization: Bearer ${GH_TOKEN}"\
         -H "X-GitHub-Api-Version: 2022-11-28" \
         "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/members?per_page=100" |
         jq '.[].login' | tr -d "\"")"

    echo " - Adding/Updating users"
    for user in "${USERS_ARR[@]}"
    do
        local role
        role="member"
        if echo "$MAINTAINERS" | grep -q "$user"; then
            role="maintainer"
        fi
        add_user_curl "$role"
        # Remove user from GH_USERS after updating/adding them to GH (echo is there to avoid premature exit)
        GH_USERS="$(echo "$GH_USERS" | grep -vFx "$user" || echo -n "")"
    done
}

remove_users() {
    # GH_USERS shrinks during add_users to users not in the yaml file but on GH (i.e., users to remove)
    # so add these users to remove to an array
    IFS=';' read -r -a USERS_TO_REMOVE_ARR <<< "$(echo "$GH_USERS" | tr '\n' ';' | sed 's+;$++')"
    if [[ "${#USERS_TO_REMOVE_ARR[@]}" == "0" ]]; then
        return 0
    fi
    echo " - Removing extra users"
    for user in "${USERS_TO_REMOVE_ARR[@]}"
    do
        remove_user_curl "$user"
    done
}

remove_repos() {
    # GH_REPOS shrinks during update_repo_roles to repos not in the yaml file but on GH (i.e., repos to remove)
    # so add these repos to remove to an array
    IFS=';' read -r -a REPOS_TO_REMOVE_ARR <<< "$(echo "$GH_REPOS" | tr '\n' ';' | sed 's+;$++')"
    if [[ "${#REPOS_TO_REMOVE_ARR[@]}" == "0" ]]; then
        return 0
    fi
    echo " - Removing extra repos"
    for repo in "${REPOS_TO_REMOVE_ARR[@]}"
    do
        remove_repo_curl "$repo"
    done
}

update_repo_roles() {
    echo " - Updating repos"
    GH_REPOS="$(curl -sL \
                     -H "Accept: application/vnd.github+json" \
                     -H "Authorization: Bearer ${GH_TOKEN}"\
                     -H "X-GitHub-Api-Version: 2022-11-28" \
                     "https://api.github.com/orgs/$ORG/teams/$TEAM_SLUG/repos?per_page=100" |
                     jq '.[].name' | tr -d "\"")"
    
    for repo in "${REPO_ARR[@]}"
    do
        update_repo_role_curl "$repo"
        # Remove the repo just added to the team from the GH_REPOS string
        GH_REPOS="$(echo "$GH_REPOS" | grep -vFx "$repo" || echo -n "")"
    done


}


update_team() {
    if echo "$GH_TEAM_SLUGS" | grep -qx "$TEAM_SLUG"; then
        echo " - Team slug exists on Github. Updating team to correspond with yaml file now"
    else
        echo " - Could not find team with slug: $TEAM_SLUG on Github. Creating new team now"
        create_team_curl
    fi
    update_team_curl
    add_users
    remove_users
    update_repo_roles
    remove_repos
}


exit_invalid() {
    local usage
    usage="Usage: $0 [option] file.yaml\noptions:\n\
    -u - Update all teams to correspond with the specified yaml file\n\
    -d - Delete all teams in the specified yaml file"
    echo -e "$usage" 1>&2
    exit 1
}

handle_command_line() {
    FLAGS=""
    
    if [[ "$1" != "-d" && "$1" != "-u" ]]; then
        exit_invalid
    elif [[ "$1" == "-d" ]]; then
        FLAGS+="d"
    else
        FLAGS+="u"
    fi
    YAML_FILE="$2"
    length=${#YAML_FILE}
    if [[ "${YAML_FILE:$((length-5)):5}" != ".yaml" && "${YAML_FILE:$((length-4)):4}" != ".yml" ]]; then
        echo "Expected .yaml file as 2nd argument but got: $YAML_FILE" 1>&2
        exit_invalid
    fi
}

main() {

    handle_command_line "$@"
    # shellcheck source=/dev/null
    source "$ROOT_DIR/tools/general/utilities.sh"
    authorize_connection_curl
    # Works as long as there are less than 100 teams
    GITHUB_TEAM_CONTENTS="$(curl -sL \
        -H "Accept: application/vnd.github+json" \
        -H "Authorization: Bearer ${GH_TOKEN}"\
        -H "X-GitHub-Api-Version: 2022-11-28" \
        "https://api.github.com/orgs/$ORG/teams?per_page=100")"

    YAML_CONTENTS="$(yq 'explode(.) | ... comments=""' "$YAML_FILE")" 2> /dev/null || 
    { 
    echo "Error: Cannot open file: $YAML_FILE" 1>&2 && exit_invalid
    }
    # Read just the team slugs from the yaml file into an array
    IFS=';' read -r -a YAML_TEAM_SLUG_ARR <<< "$(echo "$YAML_CONTENTS" | yq '.team | keys' | sed 's+- ++g' | tr '\n' ';' | sed 's+;$++')"
    # Read the Github team slugs into a string variable
    GH_TEAM_SLUGS="$(echo "$GITHUB_TEAM_CONTENTS" | jq '.[].slug' | sed 's+"++g')"
    MAINTAINERS="\"colbynh\""
    TEAM_SLUG=""

    if [[ "$FLAGS" == *"d"* ]]; then
        user_log_message "Deleting teams from yaml file: $YAML_FILE"
        for TEAM_SLUG in "${YAML_TEAM_SLUG_ARR[@]}"
        do
            if echo "$GH_TEAM_SLUGS" | grep -xq "$TEAM_SLUG"; then
                echo " - Deleting $TEAM_SLUG now"
                delete_team_curl "$TEAM_SLUG"
            else
                echo " - Cannot delete $TEAM_SLUG. Reason: Not found on github" 1>&2
            fi
        done
        user_log_message "Finished deleting teams from yaml file: $YAML_FILE"
    elif [[ "$FLAGS" == *"u"* ]]; then
        user_log_message "Updating Github teams based on file: $YAML_FILE"
        for TEAM_SLUG in "${YAML_TEAM_SLUG_ARR[@]}"
        do
            user_log_message "Working on team: $TEAM_SLUG"
            get_team_info_from_yaml
            update_team
            # Remove team from GH_TEAM_SLUGS after updating it so we know what teams to remove afterwards
            GH_TEAM_SLUGS="$(echo "$GH_TEAM_SLUGS" | grep -vFx "$TEAM_SLUG" || echo -n "")"
            echo "Finished working on team"
        done
        # Read just the Github team slugs into an array
        IFS=';' read -r -a GH_TEAM_SLUGS_ARR <<< "$(echo "$GH_TEAM_SLUGS" | tr '\n' ';' | sed 's+;$++g')"
        if [[ "${#GH_TEAM_SLUGS_ARR[@]}" != "0" ]]; then
            user_log_message "Deleting teams not listed in $YAML_FILE"
            for TEAM_SLUG in "${GH_TEAM_SLUGS_ARR[@]}"
            do
                echo "NOT ACTUALLY - Deleting team with slug: $TEAM_SLUG"
                delete_team_curl "$TEAM_SLUG"
            done
        fi
        user_log_message "Finished updating Github teams based on file: $YAML_FILE"
    fi
}


main "$@"


/home/runner/work/techops/techops/tools/general/utilites.sh
/Users/operix/code/operix/techops/tools/general/utilities.sh