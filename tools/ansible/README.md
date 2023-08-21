# Ansible

Ansible Documentation:
 <https://docs.ansible.com/ansible/latest/index.html#ansible-documentation>

Ansible is an IT automation tool. It can configure systems, deploy software, and orchestrate more advanced IT tasks such as continuous deployments or zero downtime rolling updates.

---

## [Executing a Playbook](#executing-a-playbook)

1. launch into the ansible container

    ```bash
    cd ~/code/operix/techops/ansible
    ./ansible.sh
    ```

2. once in ansible container load the appropriate keys into ssh-add (it will promt for passphrase if needed)

    ```bash
    ssh-add ~/.ssh/<keys_to_add>
    ```

3. run the playbook pasing the appropriate user to the command.

    ```bash
    # ex: running the get-os-version playbook
    ansible-playbook playbooks/get-os-version.yaml -e "ansible_user=ec2-user" -i inventories/dca3/hosts --limit cassandra

    # ex: running the add-users playbook
    ansible-playbook playbooks/add-users.yaml -e "devops=true ansible_user=ec2-user ansible_ssh_private_key_file=<path to ec2-user key>" -i inventories/prod/hosts --limit devops_jump
    ```

---

### To run a playbook against an entire inventory file

```bash
ansible-playbook playbooks/<playbook>.yaml -i inventories/<inventory_dir>/hosts 
```

### To run a playbook against a `group` of hosts in the hosts listed an inventory file

```bash
ansible-playbook playbooks/<playbook>.yaml -i inventories/<inventory_dir>/hosts --limit <group>
```

### To run a playbook against a `single host` in the hosts listed an inventory file

```bash
ansible-playbook playbooks/<playbook>.yaml -i inventories/<inventory_dir>/hosts --limit <hostname>
```

### check the syntax of a playbook prior to running

```bash
ansible-playbook --syntax-check playbooks/<playbook>.yaml -i inventory/<inventory_dir>/hosts
```

### check to see what will be changed when playbook is run

```bash
ansible-playbook --check playbooks/<playbook>.yaml -i inventory/<inventory_dir>/hosts
```

### over-ride variables with --extra-vars on command line

```bash
ansible-playbook  playbooks/<playbook>.yaml -i inventory/<inventory_dir>/hosts -e "ansible_user=ec2-user ansible_ssh_private_key_file=somekeyfile"
```
---

## [SSH keys](#ssh-keys)

- the ansible container mounts your `~/.ssh/` directory so you can ssh-add any key you have.

---

## [other useful info](#other-useful-info)

- most of the wrapper scirpts the ansible/wrappers directory are out of date and may not run in the ansible container.
