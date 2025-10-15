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
    echo "Usage: $0 <install|install-nodegroup|upgrade-scaleset|upgrade-controller|uninstall|uninstall-nodegroup|troubleshoot> <dev|stage|prod>"
    echo ""
    echo "Examples:"
    echo "  $0 install dev"
    echo "  $0 troubleshoot prod"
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

troubleshoot_arc() {
    echo "🔍 Troubleshooting GitHub Actions Runner Controller..."
    
    echo "📋 Controller pods status:"
    kubectl get pods -n "$RUNNERS_SYSTEM_NAMESPACE" -o wide
    
    echo "📋 Runner pods status:"
    kubectl get pods -n "$RUNNERS_NAMESPACE" -o wide
    
    echo "📋 EphemeralRunnerSet status:"
    kubectl get ephemeralrunnersets -n "$RUNNERS_NAMESPACE" -o wide 2>/dev/null || echo "No EphemeralRunnerSets found"
    
    echo "📋 AutoScalingRunnerSet status:"
    kubectl get autoscalingrunnersets -n "$RUNNERS_NAMESPACE" -o wide 2>/dev/null || echo "No AutoScalingRunnerSets found"
    
    echo "📋 AutoScalingListener status:"
    kubectl get autoscalinglisteners -n "$RUNNERS_NAMESPACE" -o wide 2>/dev/null || echo "No AutoScalingListeners found"
    
    echo "📋 Recent Controller logs:"
    kubectl logs -n "$RUNNERS_SYSTEM_NAMESPACE" -l app.kubernetes.io/name=gha-runner-scale-set-controller --tail=30 --since=5m || echo "No controller logs available"
    
    echo "📋 Recent Listener logs:"
    kubectl logs -n "$RUNNERS_NAMESPACE" -l app.kubernetes.io/part-of=gha-runner-scale-set --tail=30 --since=5m || echo "No listener logs available"
    
    echo "📋 Recent Runner pod logs:"
    RUNNER_PODS=$(kubectl get pods -n "$RUNNERS_NAMESPACE" -l app.kubernetes.io/name=gha-runner-scale-set-runner --no-headers -o custom-columns=":metadata.name" | head -3)
    for pod in $RUNNER_PODS; do
        echo "--- Logs for $pod ---"
        kubectl logs -n "$RUNNERS_NAMESPACE" "$pod" --tail=20 --since=5m || echo "No logs for $pod"
    done
    
    echo "📋 RBAC check for controller:"
    kubectl auth can-i create ephemeralrunnersets --as=system:serviceaccount:$RUNNERS_SYSTEM_NAMESPACE:$RELEASE_CONTROLLER-gha-runner-scale-set-controller -n "$RUNNERS_NAMESPACE"
    kubectl auth can-i patch ephemeralrunnersets --as=system:serviceaccount:$RUNNERS_SYSTEM_NAMESPACE:$RELEASE_CONTROLLER-gha-runner-scale-set-controller -n "$RUNNERS_NAMESPACE"
    
    echo "📋 Secret status:"
    kubectl get secret "$GITHUB_SECRET_NAME" -n "$RUNNERS_NAMESPACE" -o yaml | grep -E "(name:|namespace:|data:|github_token:)" || echo "Secret not found"
    
    echo "📋 Node resources:"
    kubectl describe nodes | grep -E "(Name:|Allocatable:|Allocated resources:)" -A 10
    
    echo "📋 Events in runner namespace:"
    kubectl get events -n "$RUNNERS_NAMESPACE" --sort-by='.lastTimestamp' --field-selector type=Warning | tail -10
}

troubleshoot_networking() {
            echo "Troubleshooting networking issues..."
            
            echo "Checking AWS CNI pods status..."
            kubectl get pods -n kube-system | grep aws-node
            
            echo "Restarting AWS CNI DaemonSet..."
            kubectl rollout restart daemonset/aws-node -n kube-system
            kubectl rollout status daemonset/aws-node -n kube-system
        
            echo "Checking node readiness..."
            kubectl get nodes -o wide
            
            echo "Checking for failed pods..."
            kubectl get pods --all-namespaces --field-selector=status.phase=Failed

            echo "Checking CoreDNS status..."
            kubectl get pods -n kube-system -l k8s-app=kube-dns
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
        helm uninstall "$INSTALLATION_NAME" -n "$RUNNERS_NAMESPACE" || true
    else
        echo "ℹ️ Runner Helm release $INSTALLATION_NAME not found. Skipping."
    fi

    echo "🗑 Uninstalling ARC controller $RELEASE_CONTROLLER..."
    if helm status "$RELEASE_CONTROLLER" -n "$RUNNERS_SYSTEM_NAMESPACE" >/dev/null 2>&1; then
        helm uninstall "$RELEASE_CONTROLLER" -n "$RUNNERS_SYSTEM_NAMESPACE" || true
    else
        echo "ℹ️ Controller Helm release $RELEASE_CONTROLLER not found. Skipping."
    fi

    echo "Deleting all pods in namespaces..."
    kubectl delete pods --all -n "$RUNNERS_NAMESPACE" --grace-period=0 --force 2>/dev/null || true
    kubectl delete pods --all -n "$RUNNERS_SYSTEM_NAMESPACE" --grace-period=0 --force 2>/dev/null || true

    echo "Deleting GitHub token secret: $GITHUB_SECRET_NAME"
    kubectl delete secret "$GITHUB_SECRET_NAME" -n "$RUNNERS_NAMESPACE" --ignore-not-found=true || true

    # Delete all other resources in the namespaces
    echo "🧹 Cleaning up all resources in namespaces..."
    for NS in "$RUNNERS_NAMESPACE" "$RUNNERS_SYSTEM_NAMESPACE"; do
        if kubectl get ns "$NS" >/dev/null 2>&1; then
            echo "Cleaning namespace $NS..."
            kubectl delete all --all -n "$NS" --grace-period=0 --force 2>/dev/null || true
            kubectl delete pvc --all -n "$NS" --grace-period=0 --force 2>/dev/null || true
            kubectl delete configmap --all -n "$NS" --grace-period=0 --force 2>/dev/null || true
            kubectl delete secret --all -n "$NS" --grace-period=0 --force 2>/dev/null || true
        fi
    done

    force_delete_crds

    force_delete_namespaces

    echo "Uninstall completed"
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

force_delete_crds() {
    echo "Force deleting GitHub Actions Runner CRDs..."
    
    CRDS=(
        "ephemeralrunners.actions.github.com"
        "autoscalingrunnersets.actions.github.com" 
        "autoscalinglisteners.actions.github.com"
    )
    
    for CRD in "${CRDS[@]}"; do
        echo "Force deleting CRD: $CRD"
        
        if kubectl get crd "$CRD" >/dev/null 2>&1; then
            echo "  Deleting all instances of $CRD..."
            kubectl delete "${CRD%%.actions.github.com}" --all --all-namespaces --ignore-not-found=true --timeout=10s || true
            
            echo "Removing finalizers from all instances..."
            kubectl get "${CRD%%.actions.github.com}" --all-namespaces -o json | \
            jq '.items[] | select(.metadata.finalizers != null) | .metadata.name + " " + .metadata.namespace' -r | \
            while read name namespace; do
                kubectl patch "${CRD%%.actions.github.com}" "$name" -n "$namespace" --type merge -p '{"metadata":{"finalizers":[]}}' 2>/dev/null || true
            done
            
            echo "Removing finalizers from CRD $CRD..."
            kubectl patch crd "$CRD" --type merge -p '{"metadata":{"finalizers":[]}}' 2>/dev/null || true
            
            echo "Force deleting CRD $CRD..."
            kubectl delete crd "$CRD" --ignore-not-found=true --timeout=10s || true
            
            if kubectl get crd "$CRD" >/dev/null 2>&1; then
                echo "Using replace method for $CRD..."
                kubectl get crd "$CRD" -o json | jq '.metadata.finalizers=[]' | kubectl replace -f - || true
            fi
        else
            echo "CRD $CRD already deleted or doesn't exist"
        fi
    done
    
    echo "CRD force deletion completed"
}

force_delete_namespaces() {
    echo "Force deleting stuck namespaces..."
    
    NAMESPACES=("$RUNNERS_NAMESPACE" "$RUNNERS_SYSTEM_NAMESPACE")
    
    for NS in "${NAMESPACES[@]}"; do
        echo "Processing namespace: $NS"
        
        if kubectl get ns "$NS" >/dev/null 2>&1; then
            NS_STATUS=$(kubectl get ns "$NS" -o jsonpath='{.status.phase}')
            echo "Namespace $NS status: $NS_STATUS"
            
            if [ "$NS_STATUS" = "Terminating" ]; then
                echo "Namespace $NS is stuck in Terminating state"
                
                echo "Removing finalizers from all resources..."
                for resource in $(kubectl api-resources --namespaced=true --verbs=list -o name); do
                    kubectl get "$resource" -n "$NS" -o json 2>/dev/null | \
                    jq '.items[] | select(.metadata.finalizers != null) | .metadata.name' -r 2>/dev/null | \
                    while read name; do
                        kubectl patch "$resource" "$name" -n "$NS" --type merge -p '{"metadata":{"finalizers":[]}}' 2>/dev/null || true
                    done
                done
        
                echo "Removing finalizers from namespace $NS..."
                kubectl patch ns "$NS" --type merge -p '{"metadata":{"finalizers":[]}}' 2>/dev/null || true
                
                echo "Force deleting namespace $NS..."
                kubectl get namespace "$NS" -o json | jq '.spec.finalizers=[]' | kubectl replace --raw "/api/v1/namespaces/$NS/finalize" -f - || true
                
                sleep 5
                if kubectl get ns "$NS" >/dev/null 2>&1; then
                    echo " Namespace still exists, using alternative method..."
                    kubectl delete ns "$NS" --grace-period=0 --force --timeout=10s || true
                fi
            else
                echo "Deleting namespace $NS normally..."
                kubectl delete ns "$NS" --grace-period=0 --force --timeout=30s || true
            fi
        else
            echo "Namespace $NS already deleted or doesn't exist"
        fi
    done
    
    echo "Namespace force deletion completed"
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
    dev2)
        CLUSTER_NAME="dev2-k8s"
        ENV="dev2"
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
    troubleshoot-networking)
        troubleshoot_networking
        ;;
    troubleshoot-arc)
        troubleshoot_arc
        ;;
    force-delete-crds)
        force_delete_crds
        ;;
    *)
        echo "❌ Unknown command: $COMMAND"
        usage
        ;;
esac
