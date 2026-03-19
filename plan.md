# Homelab KRO Orchestration Project

## Overview

This project uses **KRO (Kubernetes Resource Orchestrator)** to orchestrate Helm-based tools for a bare metal multi-node cluster. The initial deployment includes **MetalLB** (load balancer) and **Longhorn** (cloud-native distributed block storage).

## Architecture

```mermaid
flowchart TB
    subgraph KRO["KRO Controller"]
        KROEngine["KRO Graph Engine"]
    end
    
    subgraph Resources["Orchestrated Resources"]
        MetalLB["MetalLB\nLoad Balancer"]
        Longhorn["Longhorn\nStorage"]
    end
    
    subgraph Kubernetes["Kubernetes Cluster"]
        Nodes["Multi-node\nBare Metal\nCluster"]
        SVCS["Services\n(LoadBalancer)"]
        PVC["PersistentVolumeClaims"]
    end
    
    KROEngine --> MetalLB
    KROEngine --> Longhorn
    MetalLB --> SVCS
    Longhorn --> PVC
    SVCS --> Nodes
    PVC --> Nodes
```

## Requirements

- **Kubernetes**: Multi-node bare metal cluster (v1.24+)
- **KRO**: Latest stable version
- **Helm**: v3.10+
- **MetalLB IP Pool**: 10 IPs (10.0.0.240 - 10.0.0.250)

## Project Structure

```
homelab-kro/
├── README.md
├── kro/
│   ├── install/
│   │   └── kro-install.yaml
│   └── graphs/
│       └── homelab.yaml
├── helm/
│   ├── metallb/
│   │   ├── Chart.yaml
│   │   └── values.yaml
│   └── longhorn/
│       ├── Chart.yaml
│       └── values.yaml
└── scripts/
    ├── deploy.sh
    └── delete.sh
```

## Implementation Plan

### Step 1: Project Structure Setup
- Create README with project documentation
- Set up directory structure
- Add initial configuration files

### Step 2: KRO Installation
- Create KRO controller installation manifest
- Verify KRO deployment in cluster
- Test KRO API availability

### Step 3: MetalLB Configuration
- Create MetalLB HelmChart resource
- Configure IPAddressPool with 10 IPs (10.0.0.240-250)
- Set up L2Advertisement for ARP mode
- Configure namespace (metallb-system)

### Step 4: Longhorn Configuration
- Create Longhorn HelmChart resource
- Configure storage settings for multi-node
- Set up default storage class
- Configure replica count and data locality

### Step 5: KRO Graph Definition
- Define Graph resource with both HelmChart dependencies
- Configure resource dependency order
- Set up status aggregation

### Step 6: Deployment Scripts
- Create deploy.sh script
- Create delete/cleanup script
- Add validation checks

---

## KRO Installation Guide

KRO (Kubernetes Resource Orchestrator) can be installed in several ways. Choose the method that best fits your workflow.

### Method 1: Helm Installation (Recommended)

```bash
# Add the KRO Helm repository
helm repo add kro https://kro-project.github.io/kro
helm repo update

# Install KRO in kro-system namespace
helm install kro kro/kro \
  --namespace kro-system \
  --create-namespace
```

### Method 2: YAML Manifest Installation

```bash
# Install the latest KRO release
kubectl apply -f https://github.com/kro-project/kro/releases/latest/download/kro-install.yaml

# Verify installation
kubectl get pods -n kro-system
```

### Method 3: Using KRO CLI

```bash
# Install KRO CLI
curl -sL https://kro-project.github.io/kro/install.sh | bash

# Initialize KRO in your cluster
kro init
```

### Verification

After installation, verify KRO is running:

```bash
# Check KRO controller pods
kubectl get pods -n kro-system -l app.kubernetes.io/name=kro

# Check KRO API availability
kubectl api-resources | grep kro

# Check KRO CRDs
kubectl get crd | grep kro
```

### KRO Version Check

```bash
# Check installed version
kubectl get deployment -n kro-system -o jsonpath='{.items[*].spec.template.spec.containers[*].image}'
```

---

## MetalLB Configuration Details

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  namespace: metallb-system
  name: metallb-config
data:
  config: |
    address-pools:
    - name: default
      protocol: layer2
      addresses:
      - 10.0.0.240-10.0.0.250
```

## Longhorn Configuration Details

```yaml
# Key settings for multi-node cluster
persistence:
  defaultClass: true
  defaultClassReplicaCount: 3
nodeSelector:
  storage-node: "true"
replicaSoftAntiAffinity: true
```

## KRO Graph Resource Definition

The KRO Graph will define:
1. **MetalLB HelmChart** - Installs first
2. **Longhorn HelmChart** - Installs after MetalLB (or in parallel)

## Next Steps

1. **Verify cluster connectivity** - Ensure kubectl access
2. **Install KRO** - Deploy KRO controller
3. **Apply configurations** - Deploy MetalLB and Longhorn
4. **Verify deployment** - Check pods, services, and storage

## References

- [KRO Documentation](https://kro.dev)
- [MetalLB Documentation](https://metallb.universe.tf)
- [Longhorn Documentation](https://longhorn.io)
