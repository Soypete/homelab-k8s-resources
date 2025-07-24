# Homelab Kubernetes Resources

This repository contains Helm charts, deployment scripts, and GitHub Actions workflows for deploying a complete monitoring and networking stack to your Kubernetes homelab.

## Services Included

- **Tailscale Operator**: Secure mesh networking for your cluster
- **Prometheus**: Metrics collection and monitoring
- **Loki**: Log aggregation and storage
- **Grafana**: Visualization and dashboards

## Quick Start

### Prerequisites

- Kubernetes cluster (1.24+)
- `kubectl` configured to access your cluster
- `helm` (3.12+)
- Storage class named `local-path` (or update values files)

### Local Deployment

1. Clone this repository:
   ```bash
   git clone <repository-url>
   cd homelab-k8s-resources
   ```

2. Copy and configure environment variables:
   ```bash
   cp .env.example .env
   # Edit .env with your actual values
   ```

3. Deploy all services:
   ```bash
   source .env
   ./scripts/deploy-all.sh
   ```

4. Or deploy individual services:
   ```bash
   ./scripts/deploy-service.sh prometheus
   ./scripts/deploy-service.sh grafana
   ```

### GitHub Actions Deployment

1. Set up the following GitHub secrets:
   - `KUBECONFIG_DATA`: Base64 encoded kubeconfig file
   - `TAILSCALE_CLIENT_ID`: Tailscale OAuth client ID
   - `TAILSCALE_CLIENT_SECRET`: Tailscale OAuth client secret
   - `GRAFANA_ADMIN_PASSWORD`: Grafana admin password

2. Push changes to trigger deployment or use workflow dispatch

## Configuration

Each service has its own values file in the `charts/` directory:

- `charts/tailscale-operator/values.yaml`
- `charts/prometheus/values.yaml`
- `charts/loki/values.yaml`
- `charts/grafana/values.yaml`

## Accessing Services

After deployment:

- **Grafana**: `kubectl port-forward svc/grafana 3000:80 -n monitoring`
- **Prometheus**: `kubectl port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090 -n monitoring`
- **Loki**: Accessible through Grafana as a datasource

## Scripts

- `scripts/deploy-all.sh`: Deploy all services
- `scripts/deploy-service.sh <service>`: Deploy a specific service
- `scripts/uninstall-service.sh <service>`: Uninstall a service

## Workflows

- `.github/workflows/deploy.yml`: Automated deployment
- `.github/workflows/validate.yml`: Configuration validation
- `.github/workflows/cleanup.yml`: Service cleanup

## Storage Requirements

Default persistent volume sizes:
- Prometheus: 50Gi
- Loki: 50Gi
- Grafana: 10Gi
- Alertmanager: 10Gi

Update the values files if your storage requirements differ.