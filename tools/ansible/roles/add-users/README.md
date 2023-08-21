Add Users
===

## Description:
This role should be used to add users (devops and non-devops) to our Linux based VMs (CentOS/Ubuntu)

---

## Usage:

- run playbook '**ansible/playbooks/add-users.yaml**'
- See the main Ansible README.md for detail on running a playbook

### - To add **DevOps** users run the following:

- This will add the users listed in `vars/devops-users.yaml`

```
ansible-playbook playbooks/add-users.yaml -i <path-to-inventory-file\> -e "devops=true"
```


### - To add **Non-DevOps** users run the following:

- This will add the users listed in `vars/dev-users.yaml`
- This will only add **"dev"** users if the host is in **"aws dev"**


```
ansible-playbook playbooks/add-users.yaml -i <path-to-inventory-file\> -e "dev=true"
```


---
## DevOps Users

The maintained list of devops users can be found in the `vars/devops-users.yaml file`.

If any changes are made to the DevOps users, please check them in.

- the group '**devops**' will be created if not present
- enable password less sudo access for users in group '**devops**'
- create user(s) listed in `vars/devops-users.yaml`
- user(s) will be added to group '**devops**'
- user(s) .pub key file needs to be in '**files/**' directory
 - pub.key needs to be named '**<username\>_rsa.pub**'

-----
## Non-DevOps Users - this will only apply to dse and syslog nodes in DCA0

For non-DevOps users, add user(s) to `vars/devops-users.yaml file`. 

You do not need to check in any changes to `vars/devops-users.yaml file` at this point.

- the group '**dev**' will be created if not present
- enable password less sudo access for users in group 'devops'
- create user(s) listed in `vars/devops-users.yaml`
- user(s) will be added to group '**dev**'
- user(s) .pub key file needs to be in '**files/**' directory
- pub.key needs to be named '**<username\>_rsa.pub**'
