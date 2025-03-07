#!/bin/zsh

# Function to fetch merged PRs in the last 7 days
get_recently_merged_prs() {
    local repo_name="ifscore/mono"
    local token=$GITHUB_TOKEN
    local base_branch="master"
    local days_ago=7
    local github_api="https://api.github.com"

    # Get the date from 7 days ago in ISO 8601 format
    since=$(date -u -v-"$days_ago"d +"%Y-%m-%dT%H:%M:%SZ")

    # Fetch closed pull requests that targeted the base branch (master)
    prs=$(curl -s -H "Authorization: token $token" \
        -H "Accept: application/vnd.github.v3+json" \
        "$github_api/repos/$repo_name/pulls?state=closed&base=$base_branch&per_page=10")
    # echo $prs
# Check if curl encountered an error
    if [[ $? -ne 0 ]]; then
        echo "Failed to fetch PRs. Please check your network or credentials."
        return 1
    fi

    # Check if GitHub returned a valid response
    if [[ -z "$prs" || "$prs" == "[]" ]]; then
        echo "No PRs found or invalid repository."
        return 1
    fi

    # Parse the PRs and filter by the merged_at date, escaping control characters
    echo "Branches merged to master in the last $days_ago days:"
    echo "$prs" | jq -r --arg since "$since" '.[] | select(.merged_at != null and .merged_at > $since) | .head.ref'


    # if [[ $? -ne 0 ]]; then
    #     echo "An error occurred while parsing the response. Check the repository name and try again."
    # fi
}

# Main script
# read "repo_name?Enter the GitHub repository name (e.g., owner/repo): "
# echo ""

# Call the function to fetch PRs
get_recently_merged_prs "$repo_name" "$token"
