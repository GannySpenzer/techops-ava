#!/bin/bash

eksctl create nodegroup -f /techops/k8s/runners/nodegroup.yaml

export NAMESPACE="dev-arc-runners-system"
helm install arc-system \
    --namespace "${NAMESPACE}" \
    --create-namespace \
    oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller -f /techops/k8s/runners/scaleset-controller-values.yaml

kubectl create secret generic dev-arc-runners-pat \
    --from-literal=github_token="${GITHUB_PAT}" \
    -n "dev-arc-runners"

# Installation name is the runner group label name for the workflow
INSTALLATION_NAME="dev-k8s1"
NAMESPACE="dev-arc-runners"
GITHUB_CONFIG_URL="https://github.com/ifscore"

helm install "${INSTALLATION_NAME}" \
    --namespace "${NAMESPACE}" \
    --create-namespace \
    --set githubConfigUrl="${GITHUB_CONFIG_URL}" \
    --set githubConfigSecret=dev-arc-runners-pat \
    oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set -f /techops/k8s/runners/scaleset-values.yaml


helm upgrade arc oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller -n dev-arc-runners-system -f /techops/k8s/runners/scaleset-controller-values.yaml
kubectl get namespace dev-arc-runners-system -o json | jq '.spec.finalizers=[]' | kubectl replace --raw "/api/v1/namespaces/dev-arc-runners-system/finalize" -f -


# TODO: add node authorizer plugin for strict node isolation
# https://kubernetes.io/docs/reference/access-authn-authz/node/