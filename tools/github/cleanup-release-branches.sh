#!/usr/bin/env bash
# shellcheck disable=SC2086
set -o nounset
set -o errexit
set -o pipefail

# Script to clean up old release branches
# Keeps the 3 most recent branches matching "v*-release" pattern

ORG="ifscore"
DRY_RUN=false
KEEP_COUNT=3
REPO_NAME="mono"
SKIP_CONFIRM=false

usage() {
    cat << EOF
Usage: $0 [repo-name] [OPTIONS]

Clean up old release branches in an ifscore organization repository, keeping only the most recent ones.

Arguments:
    repo-name          Name of the repository in the ifscore organization (default: mono)

Options:
    -d, --dry-run      Show what would be deleted without actually deleting
    -k, --keep N       Number of recent branches to keep (default: 3)
    -y, --yes          Skip confirmation prompt (useful for CI/CD)
    -h, --help         Show this help message

Examples:
    $0 --dry-run                      # Preview what would be deleted in mono repo
    $0                                # Delete old branches in mono repo (keeps 3 most recent)
    $0 my-repo --dry-run              # Preview what would be deleted in my-repo
    $0 my-repo                        # Delete old branches in my-repo (keeps 3 most recent)
    $0 --keep 5                       # Keep 5 most recent branches in mono repo
    $0 my-repo --keep 5               # Keep 5 most recent branches in my-repo
EOF
    exit 0
}

parse_args() {
    # If first argument is not an option (doesn't start with -), it's the repo name
    if [[ $# -gt 0 ]] && [[ ! "$1" =~ ^- ]]; then
        REPO_NAME="$1"
        shift
    fi
    # Otherwise, use default "mono"
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -d|--dry-run)
                DRY_RUN=true
                shift
                ;;
            -k|--keep)
                if [[ -z "${2:-}" ]]; then
                    echo "Error: --keep requires a number" >&2
                    exit 1
                fi
                KEEP_COUNT="$2"
                shift 2
                ;;
            -y|--yes)
                SKIP_CONFIRM=true
                shift
                ;;
            -h|--help)
                usage
                ;;
            *)
                echo "Error: Unknown option: $1" >&2
                usage
                ;;
        esac
    done

    # Validate KEEP_COUNT is a positive integer
    if ! [[ "$KEEP_COUNT" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: --keep must be a positive integer" >&2
        exit 1
    fi
}

# Extract version number from branch name (e.g., "v15.10.0-release" -> "15.10.0")
extract_version() {
    local branch_name="$1"
    # Remove "v" prefix and "-release" suffix
    echo "$branch_name" | sed 's/^v//' | sed 's/-release$//'
}

# Get all release branches and sort them by version
get_sorted_branches() {
    local repo_url="git@github.com:${ORG}/${REPO_NAME}.git"
    
    # List all remote branches matching the pattern
    git ls-remote --heads "$repo_url" | \
        grep -E 'refs/heads/v[0-9]+\.[0-9]+\.[0-9]+-release$' | \
        awk '{print $2}' | \
        sed 's|^refs/heads/||' | \
        while read -r branch; do
            # Extract version for sorting
            version=$(extract_version "$branch")
            echo "$version|$branch"
        done | \
        sort -t'|' -k1,1 -V | \
        cut -d'|' -f2
}

main() {
    parse_args "$@"
    
    local repo_url="git@github.com:${ORG}/${REPO_NAME}.git"
    
    # Verify repository exists and is accessible
    if ! git ls-remote --heads "$repo_url" >/dev/null 2>&1; then
        echo "Error: Cannot access repository ${ORG}/${REPO_NAME}" >&2
        echo "       Please ensure:" >&2
        echo "       1. The repository exists in the ${ORG} organization" >&2
        echo "       2. You have access to the repository" >&2
        echo "       3. Your SSH keys are configured for GitHub" >&2
        exit 1
    fi
    
    echo "Working with repository: ${ORG}/${REPO_NAME}"
    echo ""
    
    # Get sorted list of release branches
    branches=()
    while IFS= read -r branch; do
        [[ -n "$branch" ]] && branches+=("$branch")
    done < <(get_sorted_branches)
    
    if [[ ${#branches[@]} -eq 0 ]]; then
        echo "No release branches found matching pattern 'v*-release' in ${ORG}/${REPO_NAME}"
        exit 0
    fi
    
    echo "Found ${#branches[@]} release branch(es):"
    for branch in "${branches[@]}"; do
        echo "  - $branch"
    done
    echo ""
    
    # Calculate how many to delete
    total_branches=${#branches[@]}
    if [[ $total_branches -le $KEEP_COUNT ]]; then
        echo "Only $total_branches branch(es) found. Keeping all (need $KEEP_COUNT or more to delete)."
        exit 0
    fi
    
    branches_to_delete=$((total_branches - KEEP_COUNT))
    branches_to_keep=("${branches[@]: -$KEEP_COUNT}")
    branches_to_remove=("${branches[@]:0:$branches_to_delete}")
    
    echo "Keeping the $KEEP_COUNT most recent branch(es):"
    for branch in "${branches_to_keep[@]}"; do
        echo "  ✓ $branch"
    done
    echo ""
    
    echo "Would delete $branches_to_delete old branch(es):"
    for branch in "${branches_to_remove[@]}"; do
        echo "  ✗ $branch"
    done
    echo ""
    
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "DRY RUN: No branches were deleted."
        exit 0
    fi
    
    # Confirm deletion (unless --yes flag is set)
    if [[ "$SKIP_CONFIRM" != "true" ]]; then
        read -p "Are you sure you want to delete these branches from ${ORG}/${REPO_NAME}? (yes/no): " confirmation
        if [[ "$confirmation" != "yes" ]]; then
            echo "Aborted."
            exit 0
        fi
    fi
    
    # Delete branches from remote
    deleted_count=0
    failed_count=0
    
    for branch in "${branches_to_remove[@]}"; do
        # Delete remote branch
        if git push "$repo_url" --delete "$branch" >/dev/null 2>&1; then
            echo "Deleted remote branch: $branch"
            ((deleted_count++)) || true
        else
            echo "Warning: Failed to delete remote branch: $branch" >&2
            ((failed_count++)) || true
        fi
    done
    
    echo ""
    if [[ $failed_count -eq 0 ]]; then
        echo "Successfully deleted $deleted_count branch(es) from ${ORG}/${REPO_NAME}."
    else
        echo "Completed with warnings: $deleted_count deleted, $failed_count failed." >&2
        exit 1
    fi
}

main "$@"

