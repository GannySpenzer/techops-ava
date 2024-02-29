#!/bin/bash

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <monorepo-name> <repo-1-url> [<repo-2-url> ...]"
  exit 1
fi

# Read the monorepo name and shift the arguments so only repo URLs remaster
MONOREPO_NAME="$1"
shift
# mkdir mono

git clone git@github.com:ifscore/$MONOREPO_NAME.git
cd $MONOREPO_NAME
echo "# mono" >> README.md
git add README.md
git commit -m "first commit"
git branch -M master
git push -u origin master


MONOREPO_DEFAULT_BRANCH=master

# Loop through all provided repo URLs
for REPO_URL in "$@"
do
    # Extract the repo name from its URL
    REPO_NAME=$(basename -s .git "$REPO_URL")
    
    echo "Processing $REPO_NAME"
    
    # Temporarily add the old repository as a remote
    echo adding remote $REPO_NAME-temp $REPO_URL
    git remote add $REPO_NAME-temp $REPO_URL
    git fetch $REPO_NAME-temp

    echo get default branch
    REPO_DEFAULT_BRANCH=$(git remote show $REPO_NAME-temp | grep 'HEAD branch' | cut -d' ' -f5)

    # Create a new branch for the merge
    echo "Creating a new branch for the merge"

    #   git checkout -b merge-$REPO_NAME $REPO_DEFAULT_BRANCH 
    git checkout -b merge-$REPO_NAME $MONOREPO_DEFAULT_BRANCH

    # Check if the "IFS-Base" submodule exists and remove it
    if git config --file .gitmodules --name-only --get-regexp path | grep -q "IFS-Base"; then
        echo "Removing IFS-Base submodule from $REPO_NAME"
        # Remove the submodule entry and directory
        git submodule deinit -f IFS-Base
        git rm -f IFS-Base
        # Remove the submodule's .git directory
        rm -rf .git/modules/IFS-Base
        # Remove the submodule from .gitmodules
        git config -f .gitmodules --remove-section submodule.IFS-Base
        git add .gitmodules
        git commit -m "Removed IFS-Base submodule"
    fi
    
    # Create the subdirectory and move the contents
    echo "Creating a subdirectory for the repo"
    mkdir $REPO_NAME
    git read-tree --prefix=$REPO_NAME/ -u $REPO_NAME-temp/$REPO_DEFAULT_BRANCH
    
    if [ "$REPO_NAME" != "IFS-Base" ]; then
        pushd $REPO_NAME
        rm -rf IFS-Base
        popd
    fi
    # Commit the changes
    echo "Committing the changes"

    git add .
    git commit -m "Integrated $REPO_NAME into $MONOREPO_NAME as a subdirectory"
    

    git merge --allow-unrelated-histories -s ours --no-commit $REPO_NAME-temp/$REPO_DEFAULT_BRANCH
    # git merge --allow-unrelated-histories -s ours --no-commit $REPO_NAME-temp/$REPO_DEFAULT_BRANCH
    git read-tree --prefix=$REPO_NAME/ -u $REPO_NAME-temp/$REPO_DEFAULT_BRANCH
    git commit -m "Merge $REPO_NAME into $MONOREPO_NAME"

    # Remove the temporary remote
    echo "Removing the temporary remote"
    git remote remove $REPO_NAME-temp
    
    # Switch back to master branch
    echo "Switching back to the default branch"
    git checkout $MONOREPO_DEFAULT_BRANCH
    
    # Merge the integration branch
    echo  "Merging the integration branch"
    git merge --no-ff merge-$REPO_NAME -m "Merged $REPO_NAME into monorepo"
    
    # git merge --allow-unrelated-histories merge-$REPO_NAME -m "Merged $REPO_NAME into monorepo"
    
    # Delete the integration branch
    echo "Deleting the integration branch"
    git branch -d merge-$REPO_NAME
done

# Push the changes to the monorepo on GitHub
echo "Pushing the changes to the monorepo on GitHub"
git push origin $MONOREPO_DEFAULT_BRANCH

echo "All repositories have been merged into $MONOREPO_NAME."


# ./create_mono.sh mono https://github.com/ifscore/IFS-Base https://github.com/ifscore/Tech-Tool-SaaS https://github.com/ifscore/Tech-Tool-SaaS-SMB https://github.com/ifscore/SSC https://github.com/ifscore/SSC-SMB https://github.com/ifscore/ifs-devops-portal https://github.com/ifscore/ifs-support-portal


