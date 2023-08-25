#!/usr/bin/env bash
# shellcheck disable=2116,2086,2016
set -o nounset
set -o errexit
set -o pipefail

ORG="ifscore"
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
ROOT_DIR=$(cd "$SCRIPT_DIR" && cd ../.. && pwd )
# Configure branch protection based on the input yaml file

# Queries
REPO_NAME_QUERY='query($queryString: String!) {
  search(query: $queryString, type: REPOSITORY, first: 100) {
    repositoryCount
    edges {
      node {
        ... on Repository {
          name
        }
      }
    }
  }
}'

GET_BRANCH_PROTECTION_QUERY='
query($repo_owner: String!, $repo_name: String!) { 
    repository(owner: $repo_owner, name: $repo_name) {
        name
        id
        branchProtectionRules(first: 100) {
            nodes {
                pattern
                allowsDeletions
                allowsForcePushes
                blocksCreations
                bypassForcePushAllowances(first: 100) {
                    nodes {
                        actor {
                            __typename
                            ... on User {
                                login
                            }
                            ... on Team {
                                slug
                            }
                        }
                    }
                }
                bypassPullRequestAllowances(first: 100) {
                    nodes {
                        actor {
                            __typename
                            ... on User {
                                login
                            }
                            ... on Team {
                                slug
                            }
                        }
                    }
                }
                dismissesStaleReviews
                isAdminEnforced
                lockAllowsFetchAndMerge
                lockBranch
                pattern
                pushAllowances(first: 100) {
                    nodes {
                        actor {
                            __typename
                            ... on User {
                                login
                            }
                            ... on Team {
                                slug
                            }
                        }
                    }
                }
                requireLastPushApproval
                requiredApprovingReviewCount
                requiredDeploymentEnvironments
                requiredStatusCheckContexts
                requiresApprovingReviews
                requiresCodeOwnerReviews
                requiresCommitSignatures
                requiresConversationResolution
                requiresDeployments
                requiresLinearHistory
                requiresStatusChecks
                requiresStrictStatusChecks
                restrictsPushes
                restrictsReviewDismissals
                reviewDismissalAllowances(first: 100) {
                    nodes {
                        actor {
                            __typename
                            ... on User {
                                login
                            }
                            ... on Team {
                                slug
                            }
                        }
                    }
                }
            }
        }
    } 
}'

TEAM_ID_QUERY='
query ($team_slug: String!) {
    organization(login: \"'"$ORG"'\") {
        team (slug: $team_slug){
            id
        }
    }
}'

USER_ID_QUERY='
query($login: String!) {
    user(login: $login) {
        id
    }
}'

BRANCH_PROTECTION_ID_QUERY='
query($repo_owner: String!, $repo_name: String!) { 
    repository(owner: $repo_owner, name: $repo_name) {
        branchProtectionRules(first: 100) {
            nodes {
                id
            }
        }
    }
}'

DELETE_BRANCH_MUTATION_QUERY='
mutation($delete_branch_protection_input: DeleteBranchProtectionRuleInput!) {
    deleteBranchProtectionRule(input: $delete_branch_protection_input) {
        clientMutationId
    }
}'

REPO_ID_QUERY='
query($repo_owner: String!, $repo_name: String!) { 
    repository(owner: $repo_owner, name: $repo_name) {
        id
    }
}'

CREATE_BRANCH_MUTATION_QUERY='
mutation($branch_protection_input: CreateBranchProtectionRuleInput!) {
    createBranchProtectionRule(input: $branch_protection_input) {
        clientMutationId
    }
}'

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

perform_query() {
    local query variables
    query="$1"
    variables="$2"
    query="$(echo $query)"
    # Query needs to have double quotes around it and variables needs to NOT have double quotes around it
    curl -sX POST \
    -H "Authorization: bearer ${GH_TOKEN}" \
    -H 'Content-Type: application/json' \
    -d '{ "query": "'"$query"'", "variables": '"$variables"'}' \
    "https://api.github.com/graphql"
}

get_repos() {
    local repo_variables repo_str
    
    repo_variables='{
  "queryString": "org:'"$ORG"'"
}'
    # List all repos in the ifscore organization and store them in an array called REPOS
    repo_str="$(perform_query "$REPO_NAME_QUERY" "$repo_variables" | 
    yq '.data.search.edges[].node.name' |
    tr -d '"' | tr '\n' ';' | sed 's+;$++g')"
    REPOS=()
    IFS=';' read -r -a REPOS <<< "$repo_str"
}

get_branch_protection() {
    local repo get_branch_protection_variables repo_id repo_info pattern_arr
    repo="$1"
    get_branch_protection_variables='{
          "repo_owner": "'"$ORG"'",
          "repo_name": "'"$repo"'"
    }'
    repo_info="$(perform_query "$GET_BRANCH_PROTECTION_QUERY" "$get_branch_protection_variables")"
    repo_id="$(echo "$repo_info" | jq '.data.repository.id')"
    repo_info="$(echo "$repo_info" | jq 'del(.data.repository.id)')"
    # Remove unnecessary lines before adding to the yaml file
    echo "$repo_info" | yq -P | grep -vFx "data:" | grep -vFx "  repository:" | 
    sed 's+  name:+- name:+g' >> "$YAML_FILE"
    
    # Read all of the patterns of the current repo into the pattern_arr array
    pattern_arr=()
    IFS=';' read -r -a pattern_arr <<< "$(echo "$repo_info" | 
    yq '.data.repository.branchProtectionRules.nodes[].pattern' | tr '\n' ';' | sed 's+;$++g')"
    if [[ ${#pattern_arr[@]} -gt 0 ]]; then
        for pattern in "${pattern_arr[@]}"
        do
            echo " - Downloaded rule for pattern: $pattern"
        done
    else
        echo " - No branch protection rules found"
    fi
}

download_branch_protections() {
    get_repos
    if [[ -f "$YAML_FILE" ]]; then
        local decision
        echo "Warning: This script is about to overwrite the currently existing $YAML_FILE file."
        read -r -p "To overwrite, enter [y/Y], otherwise enter anything else to exit now: " decision
        if [[ "$decision" != "y" && "$decision" != "Y" ]]; then
            echo "Exiting now."
            exit_invalid
        fi
        rm -f "$YAML_FILE"
    fi
    echo "repo:" >> "$YAML_FILE"
    if [[ ${#REPOS[@]} -gt 0 ]]; then
        for repo in "${REPOS[@]}"
        do
            echo "Downloading branch protection for repo: $repo"
            get_branch_protection "$repo"
        done
    else
        echo "No repos found in file: $YAML_FILE. Is it formatted correctly?"
    fi
}

get_team_ids() {
    local allowance team_variables team_slug_arr team_id
    allowance="$1"
    # Read the slugs of all teams for a particular allowance into the team_slug_arr array
    team_slug_arr=()
    IFS=';' read -r -a team_slug_arr <<< "$(echo "$BRANCH_PROTECTION_CONTENTS" | 
    yq ".$allowance.nodes[] | select(.actor.__typename == "'"Team"'")
    | .actor.slug" | tr '\n' ';' | sed 's+;$++g')"
    
    if [[ ${#team_slug_arr[@]} -gt 0 ]]; then
        for team_slug in "${team_slug_arr[@]}"
        do
            team_variables='{
                "team_slug": "'"$team_slug"'"    
            }'
            team_id="$(perform_query "$TEAM_ID_QUERY" "$team_variables" | yq '.data.organization.team.id')"
            if [[ "$allowance" == "bypassForcePushAllowances" ]]; then
                FORCE_PUSH_ACTOR_IDS+=("$team_id")
            elif [[ "$allowance" == "bypassPullRequestAllowances" ]]; then
                PULL_REQUEST_ACTOR_IDS+=("$team_id")
            elif [[ "$allowance" == "pushAllowances" ]]; then
                PUSH_ACTOR_IDS+=("$team_id")
            elif [[ "$allowance" == "reviewDismissalAllowances" ]]; then
                REVIEW_DISMISSAL_ACTOR_IDS+=("$team_id")
            fi
        done
    fi
}

get_user_ids() {
    local allowance user_variables user_login_arr user_id
    allowance="$1"
    # Read the logins of all users for a particular allowance into the user_login_arr array
    user_login_arr=()
    IFS=';' read -r -a user_login_arr <<< "$(echo "$BRANCH_PROTECTION_CONTENTS" | 
    yq ".$allowance.nodes[] | select(.actor.__typename == "'"User"'")
    | .actor.login" | tr '\n' ';' | sed 's+;$++g')"
    
    if [[ ${#user_login_arr[@]} -gt 0 ]]; then
        for user in "${user_login_arr[@]}"
        do
            user_variables='{
                "login": "'"$user"'"    
            }'
            user_id="$(perform_query "$USER_ID_QUERY" "$user_variables" | yq '.data.user.id')"
            if [[ "$allowance" == "bypassForcePushAllowances" ]]; then
                FORCE_PUSH_ACTOR_IDS+=("$user_id")
            elif [[ "$allowance" == "bypassPullRequestAllowances" ]]; then
                PULL_REQUEST_ACTOR_IDS+=("$user_id")
            elif [[ "$allowance" == "pushAllowances" ]]; then
                PUSH_ACTOR_IDS+=("$user_id")
            elif [[ "$allowance" == "reviewDismissalAllowances" ]]; then
                REVIEW_DISMISSAL_ACTOR_IDS+=("$user_id")
            fi
        done
    fi
}

delete_current_branch_protection_rules() {
    local repo branch_protection_id_variables branch_protection_ids
    local branch_protection_id_arr delete_branch_mutation_variables
    repo="$1"
    
    branch_protection_id_variables='{
        "repo_owner": "'"$ORG"'",
        "repo_name": "'"$repo"'"
    }'
    # Read all of the branch protection rule ids for the current repo into the branch_protection_id_arr array
    branch_protection_ids="$(perform_query "$BRANCH_PROTECTION_ID_QUERY" "$branch_protection_id_variables" |
    yq '.data.repository.branchProtectionRules.nodes[].id' | tr '\n' ';' | sed 's+;$++g')"
    branch_protection_id_arr=()
    IFS=';' read -r -a branch_protection_id_arr <<< "$branch_protection_ids"
    if [[ ${#branch_protection_id_arr[@]} -gt 0 ]]; then
        for branch_protection_id in "${branch_protection_id_arr[@]}"
        do
            delete_branch_mutation_variables='{
                "delete_branch_protection_input": {
                    "branchProtectionRuleId": "'"$branch_protection_id"'"
                }
            }'    
            perform_query "$DELETE_BRANCH_MUTATION_QUERY" "$delete_branch_mutation_variables" > /dev/null
        done
    fi
}

create_branch_protection_rule() {
    local repo pattern repo_id_variables repo_id create_branch_mutation_variables
    repo="$1"
    pattern="$2"

    # Get all of the contents of the branch protection rule
    BRANCH_PROTECTION_CONTENTS="$(echo "$YAML_CONTENTS" | yq '.repo[] | select(.name == "'"$repo"'") |
    .branchProtectionRules.nodes[] | select(.pattern == "'"$pattern"'")')"

    # Convert the team slugs and user logins to IDs for the GraphQL query
    FORCE_PUSH_ACTOR_IDS=()
    PULL_REQUEST_ACTOR_IDS=()
    PUSH_ACTOR_IDS=()
    REVIEW_DISMISSAL_ACTOR_IDS=()
    get_user_ids "bypassForcePushAllowances"
    get_user_ids "bypassPullRequestAllowances"
    get_user_ids "pushAllowances"
    get_user_ids "reviewDismissalAllowances"
    get_team_ids "bypassForcePushAllowances"
    get_team_ids "bypassPullRequestAllowances"
    get_team_ids "pushAllowances"
    get_team_ids "reviewDismissalAllowances"

    # Strip the fields which we'll populate manually from the YAML
    BRANCH_PROTECTION_CONTENTS="$(echo "$BRANCH_PROTECTION_CONTENTS" | yq 'del(.bypassForcePushAllowances)
    | del(.bypassPullRequestAllowances) | del(.pushAllowances) | del(.reviewDismissalAllowances)')"    
    
    local forcePushActorIdsJsonArr pullRequestActorIdsJsonArr pushActorIdsJsonArr reviewDismissalActorIdsJsonArr
    forcePushActorIdsJsonArr="null"
    if [[ ${#FORCE_PUSH_ACTOR_IDS[@]} -gt 0 ]]; then
        # Converts a bash array to a JSON array
        forcePushActorIdsJsonArr="$(jq --compact-output --null-input '$ARGS.positional' --args -- "${FORCE_PUSH_ACTOR_IDS[@]}")"
    fi
    pullRequestActorIdsJsonArr="null"
    if [[ ${#PULL_REQUEST_ACTOR_IDS[@]} -gt 0 ]]; then
        pullRequestActorIdsJsonArr="$(jq --compact-output --null-input '$ARGS.positional' --args -- "${PULL_REQUEST_ACTOR_IDS[@]}")"
    fi
    pushActorIdsJsonArr="null"
    if [[ ${#PUSH_ACTOR_IDS[@]} -gt 0 ]]; then
        pushActorIdsJsonArr="$(jq --compact-output --null-input '$ARGS.positional' --args -- "${PUSH_ACTOR_IDS[@]}")"
    fi
    reviewDismissalActorIdsJsonArr="null"
    if [[ ${#REVIEW_DISMISSAL_ACTOR_IDS[@]} -gt 0 ]]; then
        reviewDismissalActorIdsJsonArr="$(jq --compact-output --null-input '$ARGS.positional' --args -- "${REVIEW_DISMISSAL_ACTOR_IDS[@]}")"
    fi

    repo_id_variables='{
        "repo_owner": "'"$ORG"'",
        "repo_name": "'"$repo"'"
    }'

    repo_id="$(perform_query "$REPO_ID_QUERY" "$repo_id_variables" | yq '.data.repository.id')"

    create_branch_mutation_variables='{
        "branch_protection_input": {
            '"$(echo "$BRANCH_PROTECTION_CONTENTS" | yq -o=json -P | tr -d '{' | tr -d '}')",'
            "bypassForcePushActorIds": '"$forcePushActorIdsJsonArr"',
            "bypassPullRequestActorIds": '"$pullRequestActorIdsJsonArr"',
            "pushActorIds": '"$pushActorIdsJsonArr"',
            "reviewDismissalActorIds": '"$reviewDismissalActorIdsJsonArr"',
            "repositoryId": "'"$repo_id"'"
        }
    }'

    perform_query "$CREATE_BRANCH_MUTATION_QUERY" "$create_branch_mutation_variables" > /dev/null
    
}

exit_invalid() {
    local usage
    usage="Usage: $0 [options] file.yaml
    -d # Download the currently existing branch protection rules to the input yaml file
    -u # Upload the branch protection rules from the input yaml file to Github"
    echo -e "$usage" 1>&2
    exit 1
}

handle_command_line() {
    if [[ $# -ne 2 ]]; then
        echo "Expected 2 command line argument but got: $#. Exiting now." 1>&2
        exit_invalid
    fi
    FLAGS=""
    if [[ "$1" == "-d" ]]; then
        FLAGS+="d"
    elif [[ "$1" == "-u" ]]; then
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
    local repo_arr pattern_arr
    # shellcheck source=/dev/null
    source "$ROOT_DIR/tools/general/utilities.sh"
    handle_command_line "$@"
    authorize_connection_curl
    if [[ "$FLAGS" == "u" ]]; then
        user_log_message "Updating branch protections"
        YAML_CONTENTS="$(yq 'explode(.) | ... comments=""' "$YAML_FILE")" 2> /dev/null ||
        {
        echo "Error: Cannot open file: $YAML_FILE" 1>&2 && exit_invalid
        }
        # Read all of the repositories from the yaml file into repo_arr
        repo_arr=()
        IFS=';' read -r -a repo_arr <<< "$(echo "$YAML_CONTENTS" | yq '.repo[].name' | 
        sed 's+- ++g' | tr '\n' ';' | sed 's+;$++')"
        if [[ "${#repo_arr[@]}" == "0" ]]; then
            echo "No repos found in $YAML_FILE file, exiting now" 1>&2
            exit_invalid
        fi

        for repo in "${repo_arr[@]}"
        do
            echo "Repo: $repo"
            # Read all of the patterns for the current repo into pattern_arr
            pattern_arr=()
            IFS=';' read -r -a pattern_arr <<< "$(echo "$YAML_CONTENTS" | yq '.repo[] |
            select(.name == "'"$repo"'") | .branchProtectionRules.nodes[].pattern' |
            sed 's+- ++g' | tr '\n' ';' | sed 's+;$++')"
            if [[ ${#pattern_arr[@]} -gt 0 ]]; then
                delete_current_branch_protection_rules "$repo"
                for pattern in "${pattern_arr[@]}"
                do
                    echo " - Updating branch permissions for pattern: $pattern"
                    create_branch_protection_rule "$repo" "$pattern"
                done
                echo ""
            fi
        done
        user_log_message "Finished updating branch protections"
    elif [[ "$FLAGS" == "d" ]]; then
        download_branch_protections
    fi
}

main "$@"
