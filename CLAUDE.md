# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a Kubernetes homelab resources repository containing Helm charts, deployment scripts, and GitHub Actions workflows for deploying a complete monitoring and networking stack including Tailscale Operator, Prometheus, Loki, and Grafana.

## Architecture

The repository is organized as follows:
- `charts/`: Helm values files for each service
- `scripts/`: Local deployment and management scripts
- `.github/workflows/`: GitHub Actions for CI/CD
- `.env.example`: Template for environment variables

### Services Architecture
- **Tailscale Operator**: Provides secure mesh networking for the cluster
- **Prometheus**: Metrics collection with 30-day retention and 50GB storage
- **Loki**: Log aggregation with filesystem storage and 30-day retention
- **Grafana**: Visualization with pre-configured dashboards and datasources

### Storage Configuration
All services use `local-path` storage class by default:
- Prometheus: 50Gi
- Loki: 50Gi  
- Grafana: 10Gi
- Alertmanager: 10Gi

## Development Commands

### Local Deployment
- `./scripts/deploy-all.sh` - Deploy all services
- `./scripts/deploy-service.sh <service>` - Deploy specific service
- `./scripts/uninstall-service.sh <service>` - Uninstall service

### Service Management
- `kubectl port-forward svc/grafana 3000:80 -n monitoring` - Access Grafana
- `kubectl port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090 -n monitoring` - Access Prometheus

### Validation
- Helm chart validation is done in CI via `validate.yml` workflow
- YAML linting with yamllint
- Shell script syntax checking

## Environment Variables

Required for Tailscale:
- `TAILSCALE_CLIENT_ID`
- `TAILSCALE_CLIENT_SECRET`

Optional:
- `GRAFANA_ADMIN_PASSWORD` (defaults to admin123)

## GitHub Secrets

For GitHub Actions deployment:
- `KUBECONFIG_DATA`: Base64 encoded kubeconfig
- `TAILSCALE_CLIENT_ID`: Tailscale OAuth client ID  
- `TAILSCALE_CLIENT_SECRET`: Tailscale OAuth client secret
- `GRAFANA_ADMIN_PASSWORD`: Grafana admin password