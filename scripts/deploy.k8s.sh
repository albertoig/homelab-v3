#!/bin/bash
# deploy.sh - Deploy KRO and let it orchestrate the infrastructure
#
# Usage:
#   ./scripts/deploy.sh
#
# This script:
# 1. Checks for Flux CLI and installs if needed
# 2. Installs KRO if not present
# 3. Applies the KRO Graph which deploys MetalLB and Longhorn

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if ! command -v kubectl &> /dev/null; then
        log_error "kubectl not found."
        exit 1
    fi
    
    if ! kubectl cluster-info &> /dev/null; then
        log_error "Cannot connect to Kubernetes cluster."
        exit 1
    fi
    
    log_success "Prerequisites check passed."
}

# Check and install Flux CLI
check_flux_cli() {
    log_info "Checking for Flux CLI..."
    
    if ! command -v flux &> /dev/null; then
        log_error "Flux CLI not found."
        log_error "Please install Flux CD from: https://fluxcd.io/flux/installation/"
        exit 1
    fi
    
    log_success "Flux CLI found."
}

# Install Flux CD if not present
install_flux() {
    log_info "Checking Flux CD installation..."
    
    # Check if Flux is already installed in the cluster
    if flux check &> /dev/null; then
        log_success "Flux CD is already installed in the cluster."
    else
        log_info "Installing Flux CD..."
        flux install --timeout 5m
        log_success "Flux CD installed."
    fi
}

# Install KRO if not present
install_kro() {
    log_info "Checking KRO installation..."
    
    # Check if KRO Helm release exists
    if helm list -n kro-system -o json 2>/dev/null | grep -q '"kro"'; then
        log_success "KRO Helm chart is already installed."
    else
        log_info "Installing KRO..."
        helm install kro oci://registry.k8s.io/kro/charts/kro --namespace kro-system --create-namespace --wait --timeout 5m
        log_success "KRO installed."
    fi
}

# Deploy KRO Graph
deploy_kro_graph() {    
    log_info "Pre Install CRDS..."
    kubectl apply -k https://github.com/metallb/metallb/config/crd?ref=v0.15.3
    log_success "Installed CRDS."
    
    log_info "Deploying KRO Graph..."
    kubectl apply -f "$PROJECT_ROOT/kro/graphs/"
    kubectl apply -f "$PROJECT_ROOT/kro/instances/"
    
    log_success "KRO Graph applied. MetalLB and Longhorn will be deployed by KRO."
    log_info "Monitor deployment with: kubectl get pods -A"
}

# Main
main() {
    echo "========================================"
    echo "  Homelab KRO Deployment"
    echo "========================================"
    echo ""
    
    check_prerequisites
    check_flux_cli
    install_flux
    install_kro
    deploy_kro_graph
    
    echo ""
    log_success "========================================"
    log_success "  Deployment Complete!"
    log_success "========================================"
}

main
