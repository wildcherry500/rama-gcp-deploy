#!/bin/bash
set -e

# Single-node startup script for GCP
# This script installs and configures Zookeeper, Conductor, and Supervisor on one node

CLUSTER_NAME="${cluster_name}"
ZOOKEEPER_URL="${zookeeper_url}"

# Install dependencies
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk python3 unzip curl

# Download and extract Zookeeper
cd /tmp
curl -L -o zookeeper.tar.gz "$ZOOKEEPER_URL"
sudo mkdir -p /opt/zookeeper
sudo tar -xzf zookeeper.tar.gz -C /opt/zookeeper --strip-components=1

# Create Zookeeper data directory
sudo mkdir -p /data/zookeeper
echo "0" | sudo tee /data/zookeeper/myid

# Configure Zookeeper
sudo tee /opt/zookeeper/conf/zoo.cfg > /dev/null <<EOF
tickTime=2000
dataDir=/data/zookeeper
clientPort=2000
initLimit=5
syncLimit=2
EOF

# Create systemd service for Zookeeper
sudo tee /etc/systemd/system/zookeeper.service > /dev/null <<EOF
[Unit]
Description=Apache Zookeeper
After=network.target

[Service]
Type=forking
User=root
ExecStart=/opt/zookeeper/bin/zkServer.sh start
ExecStop=/opt/zookeeper/bin/zkServer.sh stop
ExecReload=/opt/zookeeper/bin/zkServer.sh restart
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

# Start Zookeeper
sudo systemctl daemon-reload
sudo systemctl enable zookeeper
sudo systemctl start zookeeper

# Create Rama data directory
sudo mkdir -p /data/rama

echo "Single-node initialized with Zookeeper. Waiting for Rama deployment..."
