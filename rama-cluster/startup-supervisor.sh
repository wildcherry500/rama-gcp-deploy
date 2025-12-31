#!/bin/bash
set -e

# Supervisor startup script for GCP
# This script is executed as metadata_startup_script

CLUSTER_NAME="${cluster_name}"
CONDUCTOR_HOST="${conductor_host}"
ZOOKEEPER_HOSTS="${zookeeper_hosts}"

# Install dependencies
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk python3 unzip curl

# Create data directory
sudo mkdir -p /data/rama

# Note: Rama zip will be uploaded and configured via deployment script
# This is a placeholder for the initialization process

echo "Supervisor node initialized. Waiting for Rama deployment..."
echo "Conductor host: $CONDUCTOR_HOST"
echo "Zookeeper hosts: $ZOOKEEPER_HOSTS"
