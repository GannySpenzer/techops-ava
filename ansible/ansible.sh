#!/bin/sh

docker run --rm -it \
  -v ~/.ssh/:/root/.ssh/ \
  -v "$(pwd)":/ansible/ \
  -v /var/log/ansible/ansible.log \
  operix.io.com/sre/ansible-container:1.0
