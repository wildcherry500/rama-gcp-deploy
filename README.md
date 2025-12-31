# Rama GCP Deploy

One-click Rama cluster deployment on Google Cloud Platform (GCP).

This repository provides Terraform configurations and deployment scripts to easily set up a Rama cluster on GCP, adapted from the official [rama-aws-deploy](https://github.com/redplanetlabs/rama-aws-deploy) repository.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Deployment Options](#deployment-options)
  - [Multi-Node Cluster](#multi-node-cluster)
  - [Single-Node Cluster](#single-node-cluster)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Post-Deployment](#post-deployment)
- [Cluster Management](#cluster-management)
- [Troubleshooting](#troubleshooting)
- [Architecture](#architecture)

## Prerequisites

Before you begin, ensure you have the following installed and configured:

### Required Software

1. **Terraform** (>= 1.0)
   ```bash
   # Install via package manager or download from terraform.io
   terraform --version
   ```

2. **Google Cloud SDK (gcloud)**
   ```bash
   # Install from cloud.google.com/sdk
   gcloud --version
   ```

3. **SSH Key Pair**
   ```bash
   # Generate if you don't have one
   ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
   ```

### GCP Setup

1. **Create a GCP Project**
   ```bash
   gcloud projects create your-project-id
   gcloud config set project your-project-id
   ```

2. **Enable Required APIs**
   ```bash
   gcloud services enable compute.googleapis.com
   ```

3. **Set Up Authentication**
   ```bash
   gcloud auth application-default login
   ```

4. **Configure IAM Permissions**
   
   Your account needs the following roles:
   - `roles/compute.instanceAdmin.v1`
   - `roles/compute.networkAdmin`
   - `roles/iam.serviceAccountUser`

   ```bash
   gcloud projects add-iam-policy-binding your-project-id \
     --member="user:your-email@example.com" \
     --role="roles/compute.instanceAdmin.v1"
   ```

### Rama Release

Download a Rama release from [Red Planet Labs](https://redplanetlabs.com/). You'll need:
- Rama release zip file (e.g., `rama-1.0.0.zip`)
- Rama license file (optional, for clusters > 2 nodes)

## Quick Start

### 1. Clone This Repository

```bash
git clone https://github.com/yourusername/rama-gcp-deploy.git
cd rama-gcp-deploy
```

### 2. Create Configuration File

Copy the example configuration and customize it:

```bash
# For single-node (development)
cp rama.tfvars.single.example rama.tfvars

# OR for multi-node (production)
cp rama.tfvars.multi.example rama.tfvars
```

Edit `rama.tfvars` with your values:
```hcl
project_id = "your-gcp-project-id"
cluster_name = "my-rama-cluster"
username = "ubuntu"
public_ssh_key = "~/.ssh/id_rsa.pub"
rama_source_path = "/path/to/rama-1.0.0.zip"
```

### 3. Deploy the Cluster

```bash
# Single-node deployment
./bin/rama-cluster.sh --singleNode deploy my-cluster

# Multi-node deployment
./bin/rama-cluster.sh deploy my-cluster
```

### 4. Access Your Cluster

After deployment completes, Terraform will output the cluster details:

```
cluster_ui_url = "http://34.123.45.67:8888"
conductor_public_ip = "34.123.45.67"
```

Open the Cluster UI URL in your browser to access the Rama dashboard.

## Deployment Options

### Multi-Node Cluster

A production-ready cluster with separate nodes for each component:

- **Zookeeper Nodes**: Metadata management and coordination (default: 1 node)
- **Conductor Node**: Cluster management and UI (1 node)
- **Supervisor Nodes**: Worker nodes for running modules (default: 2 nodes)

**Use case**: Production environments, high availability, scalable workloads

**Configuration**: Use `rama.tfvars.multi.example` as template

**Deploy command**:
```bash
./bin/rama-cluster.sh deploy production-cluster
```

### Single-Node Cluster

All components (Zookeeper, Conductor, Supervisor) run on a single VM.

**Use case**: Development, testing, learning Rama, cost optimization

**Configuration**: Use `rama.tfvars.single.example` as template

**Deploy command**:
```bash
./bin/rama-cluster.sh --singleNode deploy dev-cluster
```

## Configuration

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `project_id` | Your GCP project ID | `my-gcp-project` |
| `cluster_name` | Name for your cluster | `my-rama-cluster` |
| `username` | SSH username | `ubuntu` |
| `public_ssh_key` | Path to SSH public key | `~/.ssh/id_rsa.pub` |
| `rama_source_path` | Path to Rama zip file | `/path/to/rama.zip` |
| `zookeeper_url` | Zookeeper download URL | See example files |

### Optional Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `region` | `us-central1` | GCP region |
| `zone` | `us-central1-a` | GCP zone |
| `network_name` | `default` | VPC network name |
| `allowed_ip_ranges` | `["0.0.0.0/0"]` | IP ranges for firewall |
| `use_private_ip` | `false` | Use private IPs only |
| `license_source_path` | `null` | Path to license file |
| `supervisor_num_nodes` | `2` | Number of supervisors |
| `zookeeper_num_nodes` | `1` | Number of zookeepers |
| `supervisor_disk_size_gb` | `100` | Supervisor disk size |

### Machine Types

Default machine types are optimized for cost and performance:

| Component | Default Machine Type | vCPUs | Memory |
|-----------|---------------------|-------|--------|
| Conductor | `n2-standard-2` | 2 | 8 GB |
| Supervisor | `n2-standard-4` | 4 | 16 GB |
| Zookeeper | `e2-medium` | 2 | 4 GB |
| Single Node | `n2-standard-4` | 4 | 16 GB |

You can customize these in `rama.tfvars`:
```hcl
conductor_machine_type = "n2-standard-4"
supervisor_machine_type = "n2-standard-8"
```

See [GCP Machine Types](https://cloud.google.com/compute/docs/machine-types) for all options.

## Deployment

### Deploy a Cluster

```bash
# Multi-node
./bin/rama-cluster.sh deploy <cluster-name>

# Single-node
./bin/rama-cluster.sh --singleNode deploy <cluster-name>

# With Terraform options
./bin/rama-cluster.sh deploy <cluster-name> -target=google_compute_instance.conductor
```

### Check Deployment Status

```bash
./bin/rama-cluster.sh status <cluster-name>
```

### Destroy a Cluster

```bash
./bin/rama-cluster.sh destroy <cluster-name>
```

**Warning**: This permanently deletes all resources. Data cannot be recovered.

## Post-Deployment

### Accessing Nodes via SSH

The deployment script outputs SSH commands:

```bash
# Using gcloud (recommended)
gcloud compute ssh ubuntu@my-cluster-conductor --zone=us-central1-a

# Using standard SSH
ssh -i ~/.ssh/id_rsa ubuntu@<public-ip>
```

### Viewing Logs

All services use systemd and journald:

```bash
# SSH into a node, then:
sudo journalctl -u zookeeper.service -f
sudo journalctl -u conductor.service -f
sudo journalctl -u supervisor.service -f
```

### Deploying Rama Modules

After the cluster is running, deploy your Rama modules:

```bash
# Example: Deploy monitoring module
rama-<cluster-name> deploy \
  --action launch \
  --systemModule monitoring \
  --tasks 8 \
  --threads 2 \
  --workers 2
```

## Cluster Management

### Scaling Supervisors

To add more supervisor nodes:

1. Edit `rama.tfvars`:
   ```hcl
   supervisor_num_nodes = 4  # Increase from 2 to 4
   ```

2. Apply changes:
   ```bash
   cd rama-infra
   terraform apply -var-file="../rama.tfvars"
   ```

### Updating Machine Types

1. Edit `rama.tfvars` with new machine types
2. Apply changes (requires recreation of instances):
   ```bash
   cd rama-infra
   terraform apply -var-file="../rama.tfvars"
   ```

### Backup and Recovery

**Data Location**: `/data/rama` on supervisor nodes

**Backup Strategy**:
```bash
# Create snapshot of supervisor disks
gcloud compute disks snapshot <disk-name> \
  --snapshot-names=rama-backup-$(date +%Y%m%d) \
  --zone=us-central1-a
```

## Troubleshooting

### Common Issues

**Issue**: Terraform fails with authentication error

**Solution**: 
```bash
gcloud auth application-default login
gcloud config set project your-project-id
```

---

**Issue**: Cannot SSH into instances

**Solution**: Check firewall rules and SSH key configuration
```bash
gcloud compute firewall-rules list
gcloud compute instances describe <instance-name> --zone=<zone>
```

---

**Issue**: Cluster UI not accessible

**Solution**: 
1. Check if conductor is running: `sudo systemctl status conductor`
2. Verify firewall allows port 8888
3. Check public IP: `gcloud compute instances list`

---

**Issue**: Out of quota errors

**Solution**: Request quota increase in GCP Console:
- Compute Engine API → Quotas
- Request increase for CPUs, IPs, or disk space

### Getting Help

- **Rama Documentation**: https://redplanetlabs.com/docs
- **GCP Support**: https://cloud.google.com/support
- **GitHub Issues**: Open an issue in this repository

## Architecture

### Multi-Node Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    GCP Project                          │
│                                                         │
│  ┌─────────────────────────────────────────────────┐  │
│  │              VPC Network (default)               │  │
│  │                                                  │  │
│  │  ┌──────────────┐  ┌──────────────┐            │  │
│  │  │  Zookeeper   │  │  Zookeeper   │  (optional)│  │
│  │  │   Node 0     │  │   Node 1     │            │  │
│  │  └──────────────┘  └──────────────┘            │  │
│  │         │                  │                    │  │
│  │         └──────────┬───────┘                    │  │
│  │                    │                            │  │
│  │            ┌───────▼────────┐                   │  │
│  │            │   Conductor    │                   │  │
│  │            │  (Management)  │                   │  │
│  │            └───────┬────────┘                   │  │
│  │                    │                            │  │
│  │       ┌────────────┼────────────┐              │  │
│  │       │            │            │              │  │
│  │  ┌────▼─────┐ ┌───▼──────┐ ┌──▼───────┐      │  │
│  │  │Supervisor│ │Supervisor│ │Supervisor│       │  │
│  │  │  Node 0  │ │  Node 1  │ │  Node 2  │       │  │
│  │  └──────────┘ └──────────┘ └──────────┘       │  │
│  │                                                 │  │
│  └─────────────────────────────────────────────────┘  │
│                                                        │
│  Firewall Rules:                                      │
│  - Port 22 (SSH)                                      │
│  - Port 1973 (Conductor)                              │
│  - Port 8888 (UI)                                     │
│  - Port 2000 (Zookeeper)                              │
│  - Ports 3000-4000 (Supervisors)                      │
└────────────────────────────────────────────────────────┘
```

### Single-Node Architecture

```
┌─────────────────────────────────────┐
│          GCP Project                │
│                                     │
│  ┌───────────────────────────────┐ │
│  │    VPC Network (default)      │ │
│  │                               │ │
│  │  ┌─────────────────────────┐ │ │
│  │  │    Single Node VM       │ │ │
│  │  │                         │ │ │
│  │  │  ┌─────────────────┐   │ │ │
│  │  │  │   Zookeeper     │   │ │ │
│  │  │  └────────┬────────┘   │ │ │
│  │  │           │            │ │ │
│  │  │  ┌────────▼────────┐  │ │ │
│  │  │  │   Conductor     │  │ │ │
│  │  │  └────────┬────────┘  │ │ │
│  │  │           │            │ │ │
│  │  │  ┌────────▼────────┐  │ │ │
│  │  │  │   Supervisor    │  │ │ │
│  │  │  └─────────────────┘  │ │ │
│  │  │                       │ │ │
│  │  └───────────────────────┘ │ │
│  │                             │ │
│  └─────────────────────────────┘ │
└─────────────────────────────────────┘
```

## License

Apache License 2.0

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Acknowledgments

This project is adapted from [rama-aws-deploy](https://github.com/redplanetlabs/rama-aws-deploy) by Red Planet Labs.

Rama is developed by [Red Planet Labs](https://redplanetlabs.com/).
