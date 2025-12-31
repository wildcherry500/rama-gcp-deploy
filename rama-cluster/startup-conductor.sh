#!/bin/bash
set -e

# Conductor startup script for GCP
# This script is executed as metadata_startup_script

CLUSTER_NAME="${cluster_name}"
ZOOKEEPER_HOSTS="${zookeeper_hosts}"

# Install dependencies
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk python3 unzip curl

# Note: Rama zip and license will be uploaded separately via deployment script
# This is a placeholder for the initialization process

echo "Conductor node initialized. Waiting for Rama deployment..."
echo "Zookeeper hosts: $ZOOKEEPER_HOSTS"
