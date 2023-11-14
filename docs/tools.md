# Devops Tools

## Git Branch Copy Script

This Bash script is designed to copy all files from one Git branch to another while excluding the `.git` directory. It provides a simple way to replicate the changes from a source branch to a target branch, which can be especially useful when working on feature branches or making branch migrations. Or if a secret was accidentally committed to a branch it can now be removed. 

To delete a secret froma feature branch that hasnt been merged.  Run this script. Remove the secret from the new branch and then delete the original branch.
Be sure to make sure all changes are there.

### Usage

To use the script, follow these steps:

./copy-branch.sh  target_repo_path source-branch target-branch
