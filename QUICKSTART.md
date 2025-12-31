# Quick Start Guide: Deploy Rama on GCP in 10 Minutes

This guide will get you from zero to a running Rama cluster on Google Cloud Platform in about 10 minutes.

## Prerequisites Checklist

- [ ] GCP account with billing enabled
- [ ] Terraform installed (`terraform --version`)
- [ ] gcloud CLI installed (`gcloud --version`)
- [ ] SSH key pair (`~/.ssh/id_rsa.pub`)
- [ ] Rama release zip file downloaded

## Step-by-Step Deployment

### Step 1: Set Up GCP (2 minutes)

```bash
# Create or select a project
gcloud projects create my-rama-project
gcloud config set project my-rama-project

# Enable billing (do this in GCP Console if needed)

# Enable Compute Engine API
gcloud services enable compute.googleapis.com

# Authenticate
gcloud auth application-default login
```

### Step 2: Download and Configure (2 minutes)

```bash
# Extract the rama-gcp-deploy repository
tar -xzf rama-gcp-deploy.tar.gz
cd rama-gcp-deploy

# Copy and edit configuration
cp rama.tfvars.single.example rama.tfvars

# Edit rama.tfvars with your values:
# - project_id: "my-rama-project"
# - cluster_name: "dev-cluster"
# - rama_source_path: "/path/to/your/rama.zip"
# - public_ssh_key: "~/.ssh/id_rsa.pub"
nano rama.tfvars
```

### Step 3: Deploy (5 minutes)

```bash
# Deploy a single-node cluster
./bin/rama-cluster.sh --singleNode deploy dev-cluster

# Wait for deployment to complete...
# Terraform will show progress and output cluster details
```

### Step 4: Access Your Cluster (1 minute)

```bash
# Get the cluster UI URL from Terraform output
# It will look like: http://34.123.45.67:8888

# Open in your browser
open http://34.123.45.67:8888

# Or SSH into the node
gcloud compute ssh ubuntu@dev-cluster-single --zone=us-central1-a
```

## What You Just Created

- ✅ 1 VM running Ubuntu 22.04
- ✅ Zookeeper service (port 2000)
- ✅ Rama Conductor (port 1973)
- ✅ Rama Supervisor (worker)
- ✅ Cluster UI (port 8888)
- ✅ Firewall rules configured
- ✅ Public IP for access

## Next Steps

### Deploy Your First Module

```bash
# SSH into the node
gcloud compute ssh ubuntu@dev-cluster-single --zone=us-central1-a

# Upload your Rama module
# Then deploy it using the Rama CLI
cd ~/rama-*
./rama deploy --action launch --module com.example.MyModule
```

### Scale to Multi-Node

When ready for production:

1. Copy `rama.tfvars.multi.example` to `rama.tfvars`
2. Set `single_node = false`
3. Configure number of supervisors
4. Deploy: `./bin/rama-cluster.sh deploy production-cluster`

## Troubleshooting

**Problem**: "Permission denied" errors

**Solution**: Check IAM roles
```bash
gcloud projects add-iam-policy-binding my-rama-project \
  --member="user:your-email@example.com" \
  --role="roles/compute.instanceAdmin.v1"
```

---

**Problem**: Can't access Cluster UI

**Solution**: Check firewall and instance status
```bash
gcloud compute firewall-rules list
gcloud compute instances list
```

---

**Problem**: Terraform errors

**Solution**: Initialize and validate
```bash
cd rama-infra
terraform init
terraform validate
```

## Clean Up

To delete everything and stop charges:

```bash
./bin/rama-cluster.sh destroy dev-cluster
```

## Cost Estimate

**Single-node cluster** (n2-standard-4 in us-central1):
- Compute: ~$120/month
- Storage (100GB): ~$17/month
- **Total**: ~$137/month

**Multi-node cluster** (default configuration):
- 1 Conductor (n2-standard-2): ~$60/month
- 2 Supervisors (n2-standard-4): ~$240/month
- 1 Zookeeper (e2-medium): ~$25/month
- Storage: ~$34/month
- **Total**: ~$359/month

Use preemptible VMs to reduce costs by 60-80%.

## Getting Help

- Read the full [README.md](README.md)
- Check [Rama documentation](https://redplanetlabs.com/docs)
- Open a GitHub issue

---

**You're all set!** 🚀 Enjoy building with Rama on GCP.
