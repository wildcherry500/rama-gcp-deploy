#!/bin/bash
set -e

# Rama GCP Cluster Deployment Script
# Adapted from rama-aws-deploy for Google Cloud Platform

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
INFRA_DIR="$PROJECT_ROOT/rama-infra"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

function print_usage() {
    echo "Usage: $0 [OPTIONS] COMMAND CLUSTER_NAME"
    echo ""
    echo "Commands:"
    echo "  deploy      Deploy a Rama cluster"
    echo "  destroy     Destroy a Rama cluster"
    echo "  status      Show cluster status"
    echo ""
    echo "Options:"
    echo "  --singleNode    Deploy as a single-node cluster"
    echo "  --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 deploy my-cluster"
    echo "  $0 --singleNode deploy dev-cluster"
    echo "  $0 destroy my-cluster"
}

function log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

function log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

function log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

function check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check for terraform
    if ! command -v terraform &> /dev/null; then
        log_error "Terraform is not installed. Please install it first."
        exit 1
    fi
    
    # Check for gcloud
    if ! command -v gcloud &> /dev/null; then
        log_error "gcloud CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check for rama.tfvars
    if [ ! -f "$PROJECT_ROOT/rama.tfvars" ]; then
        log_error "rama.tfvars not found in $PROJECT_ROOT"
        log_error "Please create rama.tfvars based on the example files."
        exit 1
    fi
    
    # Check for auth.tfvars
    if [ ! -f "$HOME/.rama/auth.tfvars" ]; then
        log_warn "~/.rama/auth.tfvars not found. Creating directory..."
        mkdir -p "$HOME/.rama"
    fi
    
    log_info "Prerequisites check passed"
}

function deploy_cluster() {
    local cluster_name=$1
    local single_node=$2
    
    log_info "Deploying Rama cluster: $cluster_name"
    
    cd "$INFRA_DIR"
    
    # Initialize Terraform
    log_info "Initializing Terraform..."
    terraform init
    
    # Create terraform command
    local tf_cmd="terraform apply"
    tf_cmd="$tf_cmd -var=\"cluster_name=$cluster_name\""
    tf_cmd="$tf_cmd -var=\"single_node=$single_node\""
    tf_cmd="$tf_cmd -var-file=\"$PROJECT_ROOT/rama.tfvars\""
    
    if [ -f "$HOME/.rama/auth.tfvars" ]; then
        tf_cmd="$tf_cmd -var-file=\"$HOME/.rama/auth.tfvars\""
    fi
    
    # Plan
    log_info "Creating deployment plan..."
    eval "$tf_cmd -out=tfplan" || {
        log_error "Terraform plan failed"
        exit 1
    }
    
    # Apply
    log_info "Applying deployment..."
    terraform apply tfplan || {
        log_error "Terraform apply failed"
        exit 1
    }
    
    # Get outputs
    log_info "Deployment complete!"
    terraform output
    
    # Create symlink for rama CLI
    log_info "Creating rama CLI symlink..."
    mkdir -p "$HOME/.rama"
    
    # Save cluster info
    cat > "$HOME/.rama/cluster-$cluster_name.json" <<EOF
{
  "name": "$cluster_name",
  "single_node": $single_node,
  "deployed_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
    
    log_info "Cluster $cluster_name deployed successfully!"
    log_info "Next steps:"
    log_info "1. Upload Rama release: ./bin/upload-rama.sh $cluster_name /path/to/rama.zip"
    log_info "2. Access Cluster UI: $(terraform output -raw cluster_ui_url)"
}

function destroy_cluster() {
    local cluster_name=$1
    
    log_warn "Destroying Rama cluster: $cluster_name"
    log_warn "This action cannot be undone!"
    
    read -p "Are you sure you want to destroy $cluster_name? (yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        log_info "Destroy cancelled"
        exit 0
    fi
    
    cd "$INFRA_DIR"
    
    local tf_cmd="terraform destroy"
    tf_cmd="$tf_cmd -var=\"cluster_name=$cluster_name\""
    tf_cmd="$tf_cmd -var-file=\"$PROJECT_ROOT/rama.tfvars\""
    
    if [ -f "$HOME/.rama/auth.tfvars" ]; then
        tf_cmd="$tf_cmd -var-file=\"$HOME/.rama/auth.tfvars\""
    fi
    
    eval "$tf_cmd" || {
        log_error "Terraform destroy failed"
        exit 1
    }
    
    # Clean up local files
    rm -f "$HOME/.rama/cluster-$cluster_name.json"
    
    log_info "Cluster $cluster_name destroyed successfully"
}

function show_status() {
    local cluster_name=$1
    
    cd "$INFRA_DIR"
    
    log_info "Cluster status for: $cluster_name"
    terraform show
}

# Parse arguments
SINGLE_NODE=false
COMMAND=""
CLUSTER_NAME=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --singleNode)
            SINGLE_NODE=true
            shift
            ;;
        --help)
            print_usage
            exit 0
            ;;
        deploy|destroy|status)
            COMMAND=$1
            shift
            ;;
        *)
            if [ -z "$CLUSTER_NAME" ]; then
                CLUSTER_NAME=$1
            fi
            shift
            ;;
    esac
done

# Validate arguments
if [ -z "$COMMAND" ] || [ -z "$CLUSTER_NAME" ]; then
    log_error "Missing required arguments"
    print_usage
    exit 1
fi

# Check prerequisites
check_prerequisites

# Execute command
case $COMMAND in
    deploy)
        deploy_cluster "$CLUSTER_NAME" "$SINGLE_NODE"
        ;;
    destroy)
        destroy_cluster "$CLUSTER_NAME"
        ;;
    status)
        show_status "$CLUSTER_NAME"
        ;;
    *)
        log_error "Unknown command: $COMMAND"
        print_usage
        exit 1
        ;;
esac
