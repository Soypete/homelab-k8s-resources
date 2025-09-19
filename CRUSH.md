# CRUSH.md - Coding Agent Instructions

## Build/Test/Lint Commands
```bash
# Validate all Helm charts
helm template tailscale-operator tailscale/tailscale-operator --values charts/tailscale-operator/values.yaml --set oauth.clientId="test" --set oauth.clientSecret="test" > /dev/null
helm template prometheus prometheus-community/kube-prometheus-stack --values charts/prometheus/values.yaml > /dev/null
helm template loki grafana/loki --values charts/loki/values.yaml > /dev/null
helm template grafana grafana/grafana --values charts/grafana/values.yaml --set adminPassword="test" > /dev/null

# Lint YAML files
yamllint charts/ --config-data "{extends: default, rules: {line-length: {max: 120}, comments: {min-spaces-from-content: 1}}}"

# Check shell script syntax
bash -n scripts/*.sh

# Deploy services locally
./scripts/deploy-service.sh <service-name>  # Deploy single service
./scripts/deploy-all.sh                     # Deploy all services
./scripts/uninstall-service.sh <service>    # Uninstall service
```

## Code Style Guidelines
- **Shell Scripts**: Use bash with `set -e`, colored output functions (print_status, print_error), proper error handling
- **YAML**: Max line length 120 chars, 2-space indentation, comments with 1+ spaces from content
- **File Organization**: Helm values in `charts/<service>/values.yaml`, scripts in `scripts/`, workflows in `.github/workflows/`
- **Naming**: Kebab-case for files/directories, UPPER_SNAKE_CASE for env vars, lowercase for Kubernetes resources
- **Error Handling**: Always validate required env vars before use, check command availability, use dry-run for kubectl creates
- **Storage**: Default to `local-path` storage class, use explicit sizes (50Gi for monitoring, 10Gi for config)
- **Namespaces**: `tailscale` for Tailscale Operator, `monitoring` for Prometheus/Loki/Grafana
- **Helm Repos**: tailscale, prometheus-community, grafana - always update before use