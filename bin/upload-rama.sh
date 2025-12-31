#!/bin/bash
set -e

# Upload Rama release to GCP cluster nodes
# This script uploads the Rama zip file and configures the cluster

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

function log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

function log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

if [ $# -lt 2 ]; then
    echo "Usage: $0 CLUSTER_NAME RAMA_ZIP_PATH [LICENSE_PATH]"
    echo ""
    echo "Example:"
    echo "  $0 my-cluster /path/to/rama-1.0.0.zip /path/to/license.lic"
    exit 1
fi

CLUSTER_NAME=$1
RAMA_ZIP=$2
LICENSE_PATH=${3:-""}

if [ ! -f "$RAMA_ZIP" ]; then
    log_error "Rama zip file not found: $RAMA_ZIP"
    exit 1
fi

if [ -n "$LICENSE_PATH" ] && [ ! -f "$LICENSE_PATH" ]; then
    log_error "License file not found: $LICENSE_PATH"
    exit 1
fi

log_info "Uploading Rama to cluster: $CLUSTER_NAME"

# Get cluster info from Terraform
cd "$PROJECT_ROOT/rama-infra"

SINGLE_NODE=$(terraform output -json | jq -r '.single_node_public_ip.value != null')

if [ "$SINGLE_NODE" = "true" ]; then
    log_info "Detected single-node deployment"
    NODE_IP=$(terraform output -raw single_node_public_ip)
    NODE_NAME="${CLUSTER_NAME}-single"
    
    log_info "Uploading to single node: $NODE_IP"
    gcloud compute scp "$RAMA_ZIP" "${NODE_NAME}:~/rama.zip" --zone=$(terraform output -json | jq -r '.single_node_public_ip.value' | cut -d'/' -f1)
    
    if [ -n "$LICENSE_PATH" ]; then
        gcloud compute scp "$LICENSE_PATH" "${NODE_NAME}:~/license.lic"
    fi
    
    # Configure and start Rama
    gcloud compute ssh "${NODE_NAME}" --command="
        cd ~ && \
        unzip -q rama.zip && \
        cd rama-* && \
        ./rama conductor &
        sleep 5 && \
        ./rama supervisor &
    "
else
    log_info "Detected multi-node deployment"
    
    # Upload to conductor
    CONDUCTOR_IP=$(terraform output -raw conductor_public_ip)
    CONDUCTOR_NAME="${CLUSTER_NAME}-conductor"
    
    log_info "Uploading to conductor: $CONDUCTOR_IP"
    gcloud compute scp "$RAMA_ZIP" "${CONDUCTOR_NAME}:~/rama.zip"
    
    if [ -n "$LICENSE_PATH" ]; then
        gcloud compute scp "$LICENSE_PATH" "${CONDUCTOR_NAME}:~/license.lic"
    fi
    
    # Upload to supervisors
    SUPERVISOR_COUNT=$(terraform output -json supervisor_public_ips | jq -r 'length')
    
    for i in $(seq 0 $((SUPERVISOR_COUNT - 1))); do
        SUPERVISOR_NAME="${CLUSTER_NAME}-supervisor-${i}"
        log_info "Uploading to supervisor ${i}: $SUPERVISOR_NAME"
        gcloud compute scp "$RAMA_ZIP" "${SUPERVISOR_NAME}:~/rama.zip"
    done
fi

log_info "Rama uploaded successfully!"
log_info "Next: Configure and start Rama services on each node"
