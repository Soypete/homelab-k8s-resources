# K3s Cluster Setup on Raspberry Pi

This document describes the manual setup process for a K3s Kubernetes cluster on Raspberry Pi devices using Tailscale networking.

## Hardware Configuration

- **Control Plane**: Raspberry Pi 4 (1 node)
- **Worker Nodes**: Raspberry Pi devices (multiple agents)
- **Networking**: Tailscale mesh network (preferred over k3sup for easier integration)

## Prerequisites

- Raspberry Pi devices with a supported OS (Raspberry Pi OS, Ubuntu Server, etc.)
- SSH access to all nodes
- Tailscale account and auth key (generate at https://login.tailscale.com/admin/settings/keys)
- Static IP addresses or Tailscale IPs for reliable node communication

## Installation Process

### 1. Setup Control Plane (Raspberry Pi 4)

SSH into the Pi 4 and install K3s server with Tailscale VPN integration:

```bash
# Install K3s server with Tailscale VPN provider (experimental)
curl -sfL https://get.k3s.io | sh -s - server \
  --vpn-auth="name=tailscale,joinKey=<TAILSCALE_AUTH_KEY>"

# Or if K3s is already installed, add to /etc/systemd/system/k3s.service
# ExecStart=/usr/local/bin/k3s server --vpn-auth="name=tailscale,joinKey=<TAILSCALE_AUTH_KEY>"

# Start K3s server (if not already running)
sudo systemctl start k3s

# Verify server is running
sudo k3s kubectl get nodes
```

**Note**: Get your Tailscale auth key from https://login.tailscale.com/admin/settings/keys

### 2. Get Join Token

On the control plane, retrieve the token needed for worker nodes to join:

```bash
# Option 1: Generate a new token (optional)
sudo k3s token generate

# Option 2: Use the existing node token
sudo cat /var/lib/rancher/k3s/server/node-token
```

Save this token securely - you'll need it for each worker node.

### 3. Join Worker Nodes

For each worker node, SSH in and run with Tailscale VPN integration:

```bash
# Replace with your control plane's Tailscale IP and the token from step 2
curl -sfL https://get.k3s.io | K3S_URL=https://100.76.13.90:6443 \
  K3S_TOKEN=<your-token-here> sh -s - agent \
  --vpn-auth="name=tailscale,joinKey=<TAILSCALE_AUTH_KEY>"
```

**Important**: Use the same Tailscale auth key for all nodes in the cluster.

### 4. Verify Cluster

On the control plane, verify all nodes have joined:

```bash
sudo k3s kubectl get nodes -o wide
```

## Configuration Notes

### Tailscale Integration

K3s has experimental built-in support for Tailscale VPN provider (as of K3s v1.27+):

- The `--vpn-auth` flag automatically installs and configures Tailscale on each node
- All nodes join the same Tailscale network using the provided auth key
- Provides secure, encrypted communication between nodes without manual Tailscale setup
- Automatically handles node-to-node networking through Tailscale's WireGuard tunnels
- No need for complex firewall rules or port forwarding
- Nodes can be geographically distributed while maintaining secure connectivity

**Reference**: https://docs.k3s.io/networking/distributed-multicloud#integration-with-the-tailscale-vpn-provider-experimental

### K3s Server Configuration

The K3s server runs on port 6443 by default. When using Tailscale:
- Use the Tailscale IP (e.g., 100.76.13.90) for the K3S_URL
- Ensure Tailscale is running before starting K3s services

### Accessing the Cluster

To access the cluster from your local machine:

```bash
# Copy kubeconfig from the control plane
sudo cat /etc/rancher/k3s/k3s.yaml

# Save locally and update the server address to use Tailscale IP
# Replace 127.0.0.1:6443 with your control plane's Tailscale IP
```

## Troubleshooting

### Common Issues

1. **Agent fails to connect**: Verify Tailscale is running and the control plane IP is reachable
2. **Token issues**: Ensure you're using the correct token and it hasn't expired
3. **DNS resolution**: K3s uses CoreDNS by default; verify it's running with `kubectl get pods -n kube-system`

### Useful Commands

```bash
# Check K3s service status
sudo systemctl status k3s        # On server
sudo systemctl status k3s-agent  # On agents

# View K3s logs
sudo journalctl -u k3s -f        # On server
sudo journalctl -u k3s-agent -f  # On agents

# Restart K3s
sudo systemctl restart k3s       # On server
sudo systemctl restart k3s-agent # On agents
```

## Why Manual Setup Over k3sup?

While k3sup is a popular tool for bootstrapping K3s clusters, manual installation was chosen because:
- Better control over Tailscale networking configuration using K3s's built-in VPN provider support
- Direct integration with Tailscale through `--vpn-auth` flag (experimental feature)
- More straightforward troubleshooting
- Direct understanding of the setup process
- Easier to customize for specific Raspberry Pi requirements

## Next Steps

After cluster setup:
1. Deploy the local-path storage provisioner (included in K3s by default)
2. Install Helm for package management
3. Deploy monitoring stack (Prometheus, Loki, Grafana)
4. Configure Tailscale Operator for pod networking (optional)