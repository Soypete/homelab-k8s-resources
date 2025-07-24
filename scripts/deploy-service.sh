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

# Check arguments
if [ $# -eq 0 ]; then
    print_error "Usage: $0 <service-name>"
    print_error "Available services: tailscale-operator, prometheus, loki, grafana"
    exit 1
fi

SERVICE=$1
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHARTS_DIR="$SCRIPT_DIR/../charts"

# Check if kubectl and helm are available
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed or not in PATH"
    exit 1
fi

if ! command -v helm &> /dev/null; then
    print_error "helm is not installed or not in PATH"
    exit 1
fi

case $SERVICE in
    tailscale-operator)
        print_status "Deploying Tailscale Operator..."
        kubectl create namespace tailscale --dry-run=client -o yaml | kubectl apply -f -
        helm repo add tailscale https://pkgs.tailscale.com/helmcharts
        helm repo update
        
        if [ -z "$TAILSCALE_CLIENT_ID" ] || [ -z "$TAILSCALE_CLIENT_SECRET" ]; then
            print_error "TAILSCALE_CLIENT_ID and TAILSCALE_CLIENT_SECRET must be set"
            exit 1
        fi
        
        helm upgrade --install tailscale-operator tailscale/tailscale-operator \
            --namespace tailscale \
            --values "$CHARTS_DIR/tailscale-operator/values.yaml" \
            --set-string oauth.clientId="$TAILSCALE_CLIENT_ID" \
            --set-string oauth.clientSecret="$TAILSCALE_CLIENT_SECRET"
        ;;
    prometheus)
        print_status "Deploying Prometheus..."
        kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
        helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
        helm repo update
        
        helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
            --namespace monitoring \
            --values "$CHARTS_DIR/prometheus/values.yaml"
        ;;
    loki)
        print_status "Deploying Loki..."
        kubectl create namespace logging --dry-run=client -o yaml | kubectl apply -f -
        helm repo add grafana https://grafana.github.io/helm-charts
        helm repo update
        
        helm upgrade --install loki grafana/loki \
            --namespace logging \
            --values "$CHARTS_DIR/loki/values.yaml"
        ;;
    grafana)
        print_status "Deploying Grafana..."
        kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
        helm repo add grafana https://grafana.github.io/helm-charts
        helm repo update
        
        GRAFANA_PASSWORD="${GRAFANA_ADMIN_PASSWORD:-admin123}"
        helm upgrade --install grafana grafana/grafana \
            --namespace monitoring \
            --values "$CHARTS_DIR/grafana/values.yaml" \
            --set adminPassword="$GRAFANA_PASSWORD"
        
        print_status "Grafana admin password: $GRAFANA_PASSWORD"
        ;;
    *)
        print_error "Unknown service: $SERVICE"
        print_error "Available services: tailscale-operator, prometheus, loki, grafana"
        exit 1
        ;;
esac

print_status "$SERVICE deployed successfully!"