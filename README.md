# Techops
Welcome to Techops! Where you can find all things Devops!

## Setting up a new development environment
Have a new machine or need to reinstall dev tools?  Check out our [setup script](https://github.com/ifscore/techops/blob/main/docs/setup-environment.md) documentation!

## SSH and GPG Key information
### Manual creation:
Check out our Slab [doc](https://operix.slab.com/posts/standards-and-best-practices-br0llfm2).  Here you'll find out how to setup and manage your GPG/SSH keys to connect to github securely.  In addition you can find information about source control standards and best practices!

### Automated creation or rotation of both SSH and GPG Keys
 Check out our setup script [doc](https://github.com/ifscore/techops/blob/main/docs/setup-environment.md#github-key-rotation).

### Renew GPG Key
See this [section](https://github.com/ifscore/techops/blob/main/docs/setup-environment.md#gpg-key-rotation) of the setup script doc.

## Custom Github Actions
Checkout our [devops-actions](https://github.com/ifscore/devops-actions) repository! We have several reusable custom actions for many common build tasks.

## How to update github branch protection rules
We manage all of our repository's branch protection rules via a single yaml file, because infrastructure as code rules!
To update branch protect rules for any or multiple repositories. Follow these steps:
1. Create a branch off of main
2. Edit the [branch-protection.yaml](https://github.com/ifscore/techops/blob/main/tools/github/branch-protection-template.yaml) for the changes you wish to implement. See our [branch-protection-template](https://github.com/ifscore/techops/blob/main/tools/github/branch-protection.yaml) as an example.
3. Commit and push your changes to your newly created branch and open a pull request against main.
4. Post the link in the #devops slack channel for someone to review.
5. Once approved and merged a github action will run and your changes will be made. You will find your job [here](https://github.com/ifscore/techops/actions/workflows/manage-branch-protection.yaml).

## How to update github teams
We manage our Github teams via single yaml file.
To update any Team(s). Follow these steps:
1. Create a branch off of main
2. Edit the [github-teams.yaml](https://github.com/ifscore/techops/blob/main/tools/github/teams.yaml) for the changes you wish to implement. See our [branch-protection-template](https://github.com/ifscore/techops/blob/main/tools/github/branch-protection.yaml) as an example.
3. Commit and push your changes to your newly created branch and open a Pull request against main.
4. Post the link in the #devops slack channel for someone to review.
5. Once approved and merged a github action will run and your changes will be made. You can find your job [here](https://github.com/ifscore/techops/actions/workflows/manage-branch-protection.yaml).

# Terraform
See the [terraform](https://github.com/ifscore/techops/blob/main/docs/terraform.md) docs for instructions on getting setup to use terraform.

# Miscellaneous Devops Tools
See the [tools](https://github.com/ifscore/techops/blob/main/docs/tools.md) docs for more info.