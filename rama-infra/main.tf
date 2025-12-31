terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# VPC Network (using default or custom)
data "google_compute_network" "rama_network" {
  name = var.network_name
}

# Firewall rules for Rama cluster
resource "google_compute_firewall" "rama_cluster" {
  name    = "${var.cluster_name}-firewall"
  network = data.google_compute_network.rama_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]  # SSH
  }

  allow {
    protocol = "tcp"
    ports    = ["1973"]  # Conductor
  }

  allow {
    protocol = "tcp"
    ports    = ["8888"]  # Cluster UI
  }

  allow {
    protocol = "tcp"
    ports    = ["2000"]  # Zookeeper
  }

  allow {
    protocol = "tcp"
    ports    = ["3000-4000"]  # Supervisor port range
  }

  source_ranges = var.allowed_ip_ranges
  target_tags   = ["${var.cluster_name}-rama"]
}

# Internal firewall rule for cluster communication
resource "google_compute_firewall" "rama_internal" {
  name    = "${var.cluster_name}-internal"
  network = data.google_compute_network.rama_network.name

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_tags = ["${var.cluster_name}-rama"]
  target_tags = ["${var.cluster_name}-rama"]
}

# Zookeeper instances
resource "google_compute_instance" "zookeeper" {
  count        = var.single_node ? 0 : var.zookeeper_num_nodes
  name         = "${var.cluster_name}-zookeeper-${count.index}"
  machine_type = var.zookeeper_machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.zookeeper_image
      size  = 50
      type  = "pd-standard"
    }
  }

  network_interface {
    network = data.google_compute_network.rama_network.name

    dynamic "access_config" {
      for_each = var.use_private_ip ? [] : [1]
      content {
        // Ephemeral public IP
      }
    }
  }

  metadata = {
    ssh-keys = "${var.username}:${file(var.public_ssh_key)}"
  }

  tags = ["${var.cluster_name}-rama", "zookeeper"]

  metadata_startup_script = templatefile("${path.module}/../rama-cluster/startup-zookeeper.sh", {
    zookeeper_url = var.zookeeper_url
    node_id       = count.index
    cluster_name  = var.cluster_name
  })
}

# Conductor instance
resource "google_compute_instance" "conductor" {
  count        = var.single_node ? 0 : 1
  name         = "${var.cluster_name}-conductor"
  machine_type = var.conductor_machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.conductor_image
      size  = 100
      type  = "pd-standard"
    }
  }

  network_interface {
    network = data.google_compute_network.rama_network.name

    dynamic "access_config" {
      for_each = var.use_private_ip ? [] : [1]
      content {
        // Ephemeral public IP
      }
    }
  }

  metadata = {
    ssh-keys = "${var.username}:${file(var.public_ssh_key)}"
  }

  tags = ["${var.cluster_name}-rama", "conductor"]

  metadata_startup_script = templatefile("${path.module}/../rama-cluster/startup-conductor.sh", {
    cluster_name     = var.cluster_name
    zookeeper_hosts  = join(",", google_compute_instance.zookeeper[*].network_interface[0].network_ip)
    rama_source_path = var.rama_source_path
    license_path     = var.license_source_path
  })
}

# Supervisor instances
resource "google_compute_instance" "supervisor" {
  count        = var.single_node ? 0 : var.supervisor_num_nodes
  name         = "${var.cluster_name}-supervisor-${count.index}"
  machine_type = var.supervisor_machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.supervisor_image
      size  = var.supervisor_disk_size_gb
      type  = "pd-standard"
    }
  }

  network_interface {
    network = data.google_compute_network.rama_network.name

    dynamic "access_config" {
      for_each = var.use_private_ip ? [] : [1]
      content {
        // Ephemeral public IP
      }
    }
  }

  metadata = {
    ssh-keys = "${var.username}:${file(var.public_ssh_key)}"
  }

  tags = ["${var.cluster_name}-rama", "supervisor"]

  metadata_startup_script = templatefile("${path.module}/../rama-cluster/startup-supervisor.sh", {
    cluster_name    = var.cluster_name
    conductor_host  = google_compute_instance.conductor[0].network_interface[0].network_ip
    zookeeper_hosts = join(",", google_compute_instance.zookeeper[*].network_interface[0].network_ip)
    rama_source_path = var.rama_source_path
  })
}

# Single-node instance (all-in-one)
resource "google_compute_instance" "single_node" {
  count        = var.single_node ? 1 : 0
  name         = "${var.cluster_name}-single"
  machine_type = var.single_node_machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.supervisor_image
      size  = var.supervisor_disk_size_gb
      type  = "pd-standard"
    }
  }

  network_interface {
    network = data.google_compute_network.rama_network.name

    access_config {
      // Ephemeral public IP
    }
  }

  metadata = {
    ssh-keys = "${var.username}:${file(var.public_ssh_key)}"
  }

  tags = ["${var.cluster_name}-rama", "single-node"]

  metadata_startup_script = templatefile("${path.module}/../rama-cluster/startup-single-node.sh", {
    cluster_name     = var.cluster_name
    zookeeper_url    = var.zookeeper_url
    rama_source_path = var.rama_source_path
    license_path     = var.license_source_path
  })
}
