# 📘 GitHub Actions Runner CLI Utility

This utility script automates the deployment, upgrade, and teardown of self-hosted GitHub Actions runners on Kubernetes using the [actions-runner-controller Helm charts](https://github.com/actions/actions-runner-controller).

The script is idempotent, therefore if install fails at anypoint you can re-run the install command and it will pick up where it left off.
---

## 📂 Features
- Full Install of k8s ARC controller, scalesets and nodegroups for github self hosted runners
- Full Uninstall of ARC environment
- Install and uninstall EKS node groups
- Supports upgrades of individual helm charts for both the arc scaleset and the scaleset controller
- Automatic configuration based on environment (`dev`, `prod`)
- Supports persistent volume configuration
- Supports RBAC configuration
  - *NOTE*: if RBAC is need create an RBAC subfolder under the env folder labeled 'RBAC'  place any RBAC related yaml files there

---

## 🚀 Usage

```bash
./gha-runner-util.sh <command> <environment>
```

### 🔧 Commands
| Command | Description |
|--------|-------------|
| `install` | Installs the ARC controller, runner scale set, rbac (optional) and node group (if missing) |
| `upgrade-controller` | Upgrades existing ARC controller deployment |
| `upgrade-scaleset` | Upgrades existing ARC scale set deployment |
| `uninstall` | Uninstalls Helm deployments and force-deletes namespaces (Does not delete the nodegroup) |
| `install-nodegroup` | Creates the EKS node group only |
| `uninstall-nodegroup` | Deletes the EKS node group only |

### 🌐 Environments
| Name | Description |
|------|-------------|
| `dev` | Development environment, reads values from `./dev/` |
| `prod` | Production environment, reads values from `./prod/` |

---

## 📁 Directory Structure
```
├── gha-runner-util.sh
├── dev/
│   ├── gh-runner-work-pvc.yaml
│   ├── nodegroup.yaml
│   ├── scaleset-values.yaml
│   └── scaleset-controller-values.yaml
├── prod/
│   ├── nodegroup.yaml
│   ├── rbac/
│   │   ├── gha-controller-manager.yaml
│   │   ├── gha-controller-role.yaml
│   │   ├── values.yaml
│   ├── scaleset-values.yaml
│   └── scaleset-controller-values.yaml
```

---

## 📦 Persistent Storage Setup

This script uses a PersistentVolumeClaim to provide persistent runner storage.
Make sure to pre-create the PVC before installing runners:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: gha-runner-work
  namespace: <RUNNERS_NAMESPACE>
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 5Gi
  storageClassName: gp2
```

Apply the PVC:
```bash
kubectl apply -f gha-runner-work-pvc.yaml
```

---

## 🔐 GitHub PAT Secret Setup
During install, the script will prompt for a GitHub Personal Access Token (PAT) and create the required Kubernetes secret.

---

## 📎 Example
```bash
# Install dev environment
./gha-runner-util.sh install dev

# Upgrade prod scalset environment
./gha-runner-util.sh upgrade-scaleset prod

# Upgrade prod controller environment
./gha-runner-util.sh upgrade-controller prod

# Uninstall dev environment completely
./gha-runner-util.sh uninstall dev
```

---
