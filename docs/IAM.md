# This document serves as a reference for anything related to aws IAM

## Creating a IAM role for a github action
1. Login to the aws console
2. Go to IAM -> Roles -> Create Role
3. Select 'Web identity'
4. Fill in the fields according to the image below ![!\[alt text\](Isolated.png "Title")](assets/IAM-create-role-gh-action.png)
5. Create a permissions policy.  Do not include Princple ARN.
6. Name the role using the following naming convention "Github-Actions-RepoName" e.g. "Github-Actions-Techops"