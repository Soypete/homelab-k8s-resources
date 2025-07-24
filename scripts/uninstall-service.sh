#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Check arguments
if [ $# -eq 0 ]; then
    print_error "Usage: $0 <service-name>"
    print_error "Available services: tailscale-operator, prometheus, loki, grafana, all"
    exit 1
fi

SERVICE=$1

# Check if helm is available
if ! command -v helm &> /dev/null; then
    print_error "helm is not installed or not in PATH"
    exit 1
fi

uninstall_service() {
    local service=$1
    local namespace=$2
    local release=$3
    
    print_status "Uninstalling $service..."
    if helm list -n $namespace | grep -q $release; then
        helm uninstall $release -n $namespace
        print_status "$service uninstalled successfully"
    else
        print_warning "$service is not installed"
    fi
}

case $SERVICE in
    tailscale-operator)
        uninstall_service "Tailscale Operator" "tailscale" "tailscale-operator"
        ;;
    prometheus)
        uninstall_service "Prometheus" "monitoring" "prometheus"
        ;;
    loki)
        uninstall_service "Loki" "logging" "loki"
        ;;
    grafana)
        uninstall_service "Grafana" "monitoring" "grafana"
        ;;
    all)
        print_status "Uninstalling all services..."
        uninstall_service "Grafana" "monitoring" "grafana"
        uninstall_service "Loki" "logging" "loki"
        uninstall_service "Prometheus" "monitoring" "prometheus"
        uninstall_service "Tailscale Operator" "tailscale" "tailscale-operator"
        print_status "All services uninstalled"
        ;;
    *)
        print_error "Unknown service: $SERVICE"
        print_error "Available services: tailscale-operator, prometheus, loki, grafana, all"
        exit 1
        ;;
esac