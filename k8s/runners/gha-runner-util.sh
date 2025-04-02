#!/bin/bash
set -e

COMMAND="$1"
ENV="$2"

export CHART_CONTROLLER="oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller"
export CHART_RUNNER="oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set"
export CLUSTER_NAME=""
export CONTROLLER_VALUES="$ENV/scaleset-controller-values.yaml"
export GITHUB_SECRET_NAME="arc-runners-token"
export INSTALLATION_NAME="$ENV-k8s"
export NODEGROUP_NAME="github-runners-nodegroup"
export NODEGROUP_VALUES="$ENV/nodegroup.yaml"
export PVC_VALUES="$ENV/gh-runner-work-pvc.yaml"
export RELEASE_CONTROLLER="github-arc-system"
export RUNNER_VALUES="$ENV/scaleset-values.yaml"
export RUNNERS_NAMESPACE="github-arc-runners"
export RUNNERS_SYSTEM_NAMESPACE="github-arc-runners-system"

usage() {
    echo ""
    echo "Usage: $0 <install|install-nodegroup|upgrade-scaleset|upgrade-controller|uninstall|uninstall-nodegroup> <dev|stage|prod>"
    echo ""
    echo "Examples:"
    echo "  $0 install dev"
    echo "  $0 uninstall prod"
    echo ""
    exit 1
}

install_environment() {
    # Check and install nodegroup if missing
    if ! eksctl get nodegroup --cluster "$CLUSTER_NAME" --name "$NODEGROUP_NAME" 2>/dev/null | grep -q "$NODEGROUP_NAME"; then
        echo "📦 NodeGroup not found for $ENV. Installing..."
        install_nodegroup
    else
        echo "✅ NodeGroup already exists for $ENV. Checking readiness..."
    fi

    # Install ARC controller only if not installed
    if ! helm status "$RELEASE_CONTROLLER" -n "$RUNNERS_SYSTEM_NAMESPACE" >/dev/null 2>&1; then
        echo "🚀 Installing ARC controller in namespace $RUNNERS_SYSTEM_NAMESPACE..."
        helm install "$RELEASE_CONTROLLER" "$CHART_CONTROLLER" \
            --namespace "$RUNNERS_SYSTEM_NAMESPACE" \
            --create-namespace \
            -f "$CONTROLLER_VALUES"
    else
        echo "✅ ARC controller already installed in namespace $RUNNERS_SYSTEM_NAMESPACE. Skipping."
    fi

    if ! kubectl get namespace "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
        echo "📁 Namespace $RUNNERS_NAMESPACE does not exist. Creating..."
        kubectl create namespace "$RUNNERS_NAMESPACE"
    else
        echo "✅ Namespace $RUNNERS_NAMESPACE already exists."
    fi

    # Check if GitHub token secret exists
    if ! kubectl get secret "$GITHUB_SECRET_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
            echo "🔐 Retrieving GitHub PAT from AWS Secrets Manager..."
            
            GITHUB_PAT=$(aws secretsmanager get-secret-value \
            --secret-id "$ENV/github-bot-pat" \
            --query SecretString \
            --output text)

            if [[ -z "$GITHUB_PAT" ]]; then
            echo "❌ Failed to retrieve GitHub PAT from AWS Secrets Manager."
            exit 1
            fi

            echo "🔐 Creating Kubernetes secret $GITHUB_SECRET_NAME..."
            kubectl create secret generic "$GITHUB_SECRET_NAME" \
            --from-literal=github_token="$GITHUB_PAT" \
            -n "$RUNNERS_NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
    else
            echo "✅ GitHub PAT secret $GITHUB_SECRET_NAME already exists in namespace $RUNNERS_NAMESPACE. Skipping."
    fi

    # Install runner scale set only if not installed
    if ! helm status "$INSTALLATION_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
        echo "🚀 Installing runner scale set $INSTALLATION_NAME..."
        helm install "$INSTALLATION_NAME" "$CHART_RUNNER" \
            --namespace "$RUNNERS_NAMESPACE" \
            --create-namespace \
            -f "$RUNNER_VALUES"
    else
        echo "✅ Runner scale set $INSTALLATION_NAME already installed. Skipping."
    fi

    # Apply PVC only if it doesn't exist
    PVC_NAME=$(grep -E '^  name:' "$PVC_VALUES" | awk '{print $2}' || echo "gha-runner-work")
    if [[ -f "$PVC_VALUES" ]] && ! kubectl get pvc "$PVC_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
        echo "🚀 Creating PVC $PVC_NAME for runner scale set $INSTALLATION_NAME..."
        kubectl apply -f "$PVC_VALUES" -n "$RUNNERS_NAMESPACE"
    else
        echo "✅ PVC $PVC_NAME already exists in $RUNNERS_NAMESPACE. Skipping."
    fi

    # Apply all RBAC files in ./<env>/rbac/ if any exist
        RBAC_DIR="./$ENV/rbac"
        if [[ -d "$RBAC_DIR" ]] && compgen -G "$RBAC_DIR/*.yaml" > /dev/null; then
            echo "🔐 Applying all YAML files in $RBAC_DIR..."
            for file in "$RBAC_DIR"/*.yaml; do
                echo "⚙️ Applying RBAC file: $file"
                kubectl apply -f "$file"
            done
        else
            echo "ℹ️ No YAML files found in $RBAC_DIR. Skipping."
        fi
}


upgrade_controller() {
    echo "🔄 Upgrading ARC controller in namespace $RUNNERS_SYSTEM_NAMESPACE..."
    helm upgrade "$RELEASE_CONTROLLER" "$CHART_CONTROLLER" \
        --namespace "$RUNNERS_SYSTEM_NAMESPACE" \
        --install \
        --set installCRDs=true \
        -f "$CONTROLLER_VALUES"
}

upgrade_scaleset() {
    echo "🔄 Upgrading runner scale set $INSTALLATION_NAME..."
    helm upgrade "$INSTALLATION_NAME" "$CHART_RUNNER" \
        --namespace "$RUNNERS_NAMESPACE" \
        -f "$RUNNER_VALUES"
}

uninstall_environment() {
    echo "🗑 Uninstalling runner scale set $INSTALLATION_NAME..."
    if helm status "$INSTALLATION_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
        helm uninstall "$INSTALLATION_NAME" -n "$RUNNERS_NAMESPACE"
    else
        echo "ℹ️ Runner Helm release $INSTALLATION_NAME not found. Skipping."
    fi

    echo "🗑 Uninstalling ARC controller $RELEASE_CONTROLLER..."
    if helm status "$RELEASE_CONTROLLER" -n "$RUNNERS_SYSTEM_NAMESPACE" >/dev/null 2>&1; then
        helm uninstall "$RELEASE_CONTROLLER" -n "$RUNNERS_SYSTEM_NAMESPACE"
    else
        echo "ℹ️ Controller Helm release $RELEASE_CONTROLLER not found. Skipping."
    fi

    echo "🗑 Deleting GitHub token secret: $GITHUB_SECRET_NAME"
    if kubectl get secret "$GITHUB_SECRET_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
        kubectl delete secret "$GITHUB_SECRET_NAME" -n "$RUNNERS_NAMESPACE"
    else
        echo "ℹ️ GitHub secret $GITHUB_SECRET_NAME not found. Skipping."
    fi

    echo "🧹 Deleting all pods in namespaces $RUNNERS_NAMESPACE and $RUNNERS_SYSTEM_NAMESPACE..."
    kubectl delete pods --all -n "$RUNNERS_NAMESPACE" 2>/dev/null || true
    kubectl delete pods --all -n "$RUNNERS_SYSTEM_NAMESPACE" 2>/dev/null || true

    if [[ -f "$PVC_VALUES" ]]; then
        PVC_NAME=$(grep -E '^  name:' "$PVC_VALUES" | awk '{print $2}' || echo "gha-runner-work")
        if kubectl get pvc "$PVC_NAME" -n "$RUNNERS_NAMESPACE" >/dev/null 2>&1; then
            echo "🗑 Deleting PVC: $PVC_NAME"
            kubectl delete pvc "$PVC_NAME" -n "$RUNNERS_NAMESPACE"
        else
            echo "ℹ️ PVC $PVC_NAME not found. Skipping."
        fi

        if kubectl get pv gha-runner-efs-pv >/dev/null 2>&1; then
            echo "🗑 Deleting PersistentVolume gha-runner-efs-pv"
            kubectl delete pv gha-runner-efs-pv || true
            kubectl patch pv gha-runner-efs-pv -p '{"metadata":{"finalizers":null}}' --type=merge || true
        else
            echo "ℹ️ PV gha-runner-efs-pv not found. Skipping."
        fi
    fi

    echo "💣 Forcing deletion of namespaces $RUNNERS_NAMESPACE and $RUNNERS_SYSTEM_NAMESPACE..."
    for NS in "$RUNNERS_NAMESPACE" "$RUNNERS_SYSTEM_NAMESPACE"; do
        if kubectl get ns "$NS" >/dev/null 2>&1; then
            kubectl delete ns "$NS" --grace-period=0 --force || true
            kubectl get namespace "$NS" -o json | jq '.spec.finalizers=[]' | kubectl replace --raw "/api/v1/namespaces/$NS/finalize" -f - || true
            kubectl get namespace  dev-arc-runners -o json | jq '.spec.finalizers=[]' | kubectl replace --raw "/api/v1/namespaces/ dev-arc-runners/finalize" -f - || true
        else
            echo "ℹ️ Namespace $NS not found. Skipping."
        fi
    done
    # Delete any lingering CRs (check first!)
    kubectl delete autoscalingrunnerset -n "$RUNNERS_NAMESPACE" --all
    kubectl delete autoscalinglistener -n "$RUNNERS_SYSTEM_NAMESPACE" --all

    # Double-check nothing old is still hanging around
    kubectl get autoscalingrunnersets.actions.github.com --all-namespaces
    kubectl get autoscalinglisteners.actions.github.com --all-namespaces

    # Optionally, nuke Helm releases
    helm list -A | grep k8s | awk '{print $1, $2}' | while read rel ns; do helm uninstall "$rel" -n "$ns"; done

}

uninstall_nodegroup() {
  echo "🗑 Uninstalling NodeGroup for $ENV..."
  eksctl delete nodegroup -f "$NODEGROUP_VALUES"
}

install_nodegroup() {
    if [[ -f "$NODEGROUP_VALUES" ]]; then
        echo "📦 Installing NodeGroup for $ENV..."
        echo eksctl create nodegroup -f "$NODEGROUP_VALUES"
    else
        echo "❌ NodeGroup values file not found: $NODEGROUP_VALUES. Skipping"
    fi
}

# Validate Arguments
if [[ $# -ne 2 ]]; then
  usage
fi

case "$ENV" in
    dev)
        CLUSTER_NAME="dev1-k8s"
        ENV="dev"
        ;;
    stage)
        CLUSTER_NAME="stage1-k8s"
        ENV="stage"
        ;;
    prod)
        CLUSTER_NAME="prod1-east1-k8s"
        ENV="prod"
        ;;
    *)
        echo "❌ Invalid environment: $ENV"
        usage
        ;;
esac

case "$COMMAND" in
    install)
        install_environment
        ;;
    upgrade-controller)
        upgrade_controller
        ;;
    upgrade-scaleset)
        upgrade_scaleset
        ;;
    uninstall)
        uninstall_environment
        ;;
    install-nodegroup)
        install_nodegroup
        ;;
    uninstall-nodegroup)
        uninstall_nodegroup
        ;;
    *)
        echo "❌ Unknown command: $COMMAND"
        usage
        ;;
esac
