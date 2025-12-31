#!/bin/bash
set -e

# Zookeeper startup script for GCP
# This script is executed as metadata_startup_script

ZOOKEEPER_URL="${zookeeper_url}"
NODE_ID="${node_id}"
CLUSTER_NAME="${cluster_name}"

# Install dependencies
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk unzip curl

# Download and extract Zookeeper
cd /tmp
curl -L -o zookeeper.tar.gz "$ZOOKEEPER_URL"
sudo mkdir -p /opt/zookeeper
sudo tar -xzf zookeeper.tar.gz -C /opt/zookeeper --strip-components=1

# Create Zookeeper data directory
sudo mkdir -p /data/zookeeper
echo "$NODE_ID" | sudo tee /data/zookeeper/myid

# Configure Zookeeper
sudo tee /opt/zookeeper/conf/zoo.cfg > /dev/null <<EOF
tickTime=2000
dataDir=/data/zookeeper
clientPort=2000
initLimit=5
syncLimit=2
EOF

# Create systemd service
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

echo "Zookeeper node $NODE_ID started successfully"
