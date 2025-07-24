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

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed or not in PATH"
    exit 1
fi

# Check if helm is available
if ! command -v helm &> /dev/null; then
    print_error "helm is not installed or not in PATH"
    exit 1
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHARTS_DIR="$SCRIPT_DIR/../charts"

print_status "Starting deployment of all services..."

# Create namespaces
print_status "Creating namespaces..."
kubectl create namespace tailscale --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace logging --dry-run=client -o yaml | kubectl apply -f -

# Add Helm repositories
print_status "Adding Helm repositories..."
helm repo add tailscale https://pkgs.tailscale.com/helmcharts
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Deploy Tailscale Operator
print_status "Deploying Tailscale Operator..."
if [ -z "$TAILSCALE_CLIENT_ID" ] || [ -z "$TAILSCALE_CLIENT_SECRET" ]; then
    print_warning "TAILSCALE_CLIENT_ID and TAILSCALE_CLIENT_SECRET must be set"
    print_warning "Skipping Tailscale deployment"
else
    helm upgrade --install tailscale-operator tailscale/tailscale-operator \
        --namespace tailscale \
        --values "$CHARTS_DIR/tailscale-operator/values.yaml" \
        --set-string oauth.clientId="$TAILSCALE_CLIENT_ID" \
        --set-string oauth.clientSecret="$TAILSCALE_CLIENT_SECRET"
fi

# Deploy Prometheus
print_status "Deploying Prometheus..."
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
    --namespace monitoring \
    --values "$CHARTS_DIR/prometheus/values.yaml" \
    --create-namespace

# Deploy Loki
print_status "Deploying Loki..."
helm upgrade --install loki grafana/loki \
    --namespace logging \
    --values "$CHARTS_DIR/loki/values.yaml" \
    --create-namespace

# Deploy Grafana
print_status "Deploying Grafana..."
GRAFANA_PASSWORD="${GRAFANA_ADMIN_PASSWORD:-admin123}"
helm upgrade --install grafana grafana/grafana \
    --namespace monitoring \
    --values "$CHARTS_DIR/grafana/values.yaml" \
    --set adminPassword="$GRAFANA_PASSWORD"

print_status "Deployment completed!"
print_status "Waiting for pods to be ready..."

# Wait for deployments
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=prometheus -n monitoring --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=loki -n logging --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=grafana -n monitoring --timeout=300s

print_status "All services deployed successfully!"
print_status "Grafana admin password: $GRAFANA_PASSWORD"
print_status "Use 'kubectl port-forward svc/grafana 3000:80 -n monitoring' to access Grafana"