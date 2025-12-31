variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region to deploy resources"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone to deploy resources"
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "Name of the Rama cluster"
  type        = string
}

variable "network_name" {
  description = "Name of the VPC network to use"
  type        = string
  default     = "default"
}

variable "allowed_ip_ranges" {
  description = "List of IP ranges allowed to access the cluster"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # WARNING: Change this for production!
}

variable "username" {
  description = "SSH username for the instances"
  type        = string
}

variable "public_ssh_key" {
  description = "Path to the public SSH key file"
  type        = string
}

variable "rama_source_path" {
  description = "Local path to the Rama release zip file"
  type        = string
}

variable "license_source_path" {
  description = "Local path to the Rama license file (optional)"
  type        = string
  default     = null
}

variable "zookeeper_url" {
  description = "URL to download Zookeeper from"
  type        = string
}

# Machine type configurations
variable "conductor_machine_type" {
  description = "Machine type for the conductor node"
  type        = string
  default     = "n2-standard-2"
}

variable "supervisor_machine_type" {
  description = "Machine type for supervisor nodes"
  type        = string
  default     = "n2-standard-4"
}

variable "zookeeper_machine_type" {
  description = "Machine type for zookeeper nodes"
  type        = string
  default     = "e2-medium"
}

variable "single_node_machine_type" {
  description = "Machine type for single-node deployment"
  type        = string
  default     = "n2-standard-4"
}

# Image configurations
variable "conductor_image" {
  description = "Boot disk image for conductor node"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "supervisor_image" {
  description = "Boot disk image for supervisor nodes"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "zookeeper_image" {
  description = "Boot disk image for zookeeper nodes"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

# Node counts
variable "supervisor_num_nodes" {
  description = "Number of supervisor nodes"
  type        = number
  default     = 2
}

variable "zookeeper_num_nodes" {
  description = "Number of zookeeper nodes (recommended: odd number)"
  type        = number
  default     = 1
}

# Storage
variable "supervisor_disk_size_gb" {
  description = "Disk size in GB for supervisor nodes"
  type        = number
  default     = 100
}

# Network configuration
variable "use_private_ip" {
  description = "Use private IPs only (no external IPs)"
  type        = bool
  default     = false
}

# Deployment mode
variable "single_node" {
  description = "Deploy as a single-node cluster (all components on one VM)"
  type        = bool
  default     = false
}
