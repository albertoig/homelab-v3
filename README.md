# Homelab KRO Orchestration

KRO-based orchestration for homelab tools using Helm.

## Prerequisites

- Kubernetes cluster (v1.24+)
- Helm v3.10+
- kubectl configured

## Quick Start

### 1. Install KRO

```bash
# Install KRO using Helm
helm repo add kro https://kro-project.github.io/kro
helm repo update
helm install kro kro/kro --namespace kro-system --create-namespace
```

### 2. Deploy Infrastructure

```bash
# Apply the KRO Graph
kubectl apply -f kro/graphs/homelab-infrastructure.yaml
```

### 3. Verify Deployment

```bash
# Check MetalLB
kubectl get pods -n metallb-system

# Check Longhorn
kubectl get pods -n longhorn-system

# Check KRO Graph status
kubectl get graph -A
```

## Project Structure

```
.
├── README.md
├── kro/
│   ├── install/
│   │   └── kro-install.yaml
│   └── graphs/
│       └── homelab-infrastructure.yaml
├── helm/
│   ├── metallb/
│   │   └── values.yaml
│   └── longhorn/
│       └── values.yaml
└── scripts/
    ├── deploy.sh
    └── delete.sh
```

## Configuration

### MetalLB IP Pool

Default IP range: `10.0.0.240-10.0.0.250` (10 IPs)

To modify, edit [`helm/metallb/values.yaml`](helm/metallb/values.yaml).

### Longhorn

Configured for multi-node cluster with 3 replicas.

To modify, edit [`helm/longhorn/values.yaml`](helm/longhorn/values.yaml).

## Troubleshooting

### Check KRO status

```bash
kubectl get pods -n kro-system
kubectl describe graph -A
```

### Check MetalLB status

```bash
kubectl get pods -n metallb-system
kubectl get ipaddresspool -n metallb-system
```

### Check Longhorn status

```bash
kubectl get pods -n longhorn-system
kubectl get storageclass
```

## References

- [KRO Documentation](https://kro.dev)
- [MetalLB Documentation](https://metallb.universe.tf)
- [Longhorn Documentation](https://longhorn.io)
# homelab-v3
