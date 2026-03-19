#!/bin/bash
# delete.sh - Delete homelab infrastructure
#
# Usage:
#   ./scripts/delete.sh
#
# This deletes the KRO Graph which will remove MetalLB and Longhorn

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Delete KRO Graph
delete_kro_graph() {
    log_info "Deleting KRO Graph..."
    kubectl delete -f "$PROJECT_ROOT/kro/instances/" --ignore-not-found=true
    kubectl delete -f "$PROJECT_ROOT/kro/graphs/" --ignore-not-found=true
    log_success "KRO Graph deleted."
}

# Delete KRO (optional)
delete_kro() {
    log_info "Removing KRO..."
    
    
    log_success "KRO removed."
}

delete_crds() {
    log_info "Removing CRDs..."

    kubectl delete -k https://github.com/metallb/metallb/config/crd?ref=v0.15.3 --ignore-not-found=true 

    log_success "CRDs removed."
}


# Main
main() {
    echo "========================================"
    echo "  Homelab Cleanup"
    echo "========================================"
    echo ""

    delete_crds
    delete_kro_graph
    delete_kro
    
    echo ""
    log_success "========================================"
    log_success "  Cleanup Complete!"
    log_success "========================================"
}

main
