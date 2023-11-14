#!/bin/bash

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <target_repo_path> <source_branch> <target_branch>"
  exit 1
fi

source_branch="$1"
target_branch="$2"
target_repo_path="$3"

pushd "$target_repo_path" || echo "repo path: '$target_repo_path' not found..." && exit

temp_dir=$(mktemp -d)

git --work-tree="$temp_dir" checkout "$source_branch" -- .

rsync -av --exclude=".git/" --include=".github/" "$temp_dir/" ./

git checkout "$target_branch"

# Clean up the temporary directory
rm -r "$temp_dir"

echo "All files (excluding .git) and .github from '$source_branch' have been copied to '$target_branch'."
