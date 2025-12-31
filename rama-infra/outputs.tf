output "conductor_public_ip" {
  description = "Public IP address of the conductor node"
  value       = var.single_node ? null : (length(google_compute_instance.conductor) > 0 ? google_compute_instance.conductor[0].network_interface[0].access_config[0].nat_ip : null)
}

output "conductor_private_ip" {
  description = "Private IP address of the conductor node"
  value       = var.single_node ? null : (length(google_compute_instance.conductor) > 0 ? google_compute_instance.conductor[0].network_interface[0].network_ip : null)
}

output "supervisor_public_ips" {
  description = "Public IP addresses of supervisor nodes"
  value       = var.single_node ? [] : [for instance in google_compute_instance.supervisor : instance.network_interface[0].access_config[0].nat_ip]
}

output "supervisor_private_ips" {
  description = "Private IP addresses of supervisor nodes"
  value       = var.single_node ? [] : [for instance in google_compute_instance.supervisor : instance.network_interface[0].network_ip]
}

output "zookeeper_public_ips" {
  description = "Public IP addresses of zookeeper nodes"
  value       = var.single_node ? [] : [for instance in google_compute_instance.zookeeper : instance.network_interface[0].access_config[0].nat_ip]
}

output "zookeeper_private_ips" {
  description = "Private IP addresses of zookeeper nodes"
  value       = var.single_node ? [] : [for instance in google_compute_instance.zookeeper : instance.network_interface[0].network_ip]
}

output "single_node_public_ip" {
  description = "Public IP address of single-node deployment"
  value       = var.single_node ? google_compute_instance.single_node[0].network_interface[0].access_config[0].nat_ip : null
}

output "single_node_private_ip" {
  description = "Private IP address of single-node deployment"
  value       = var.single_node ? google_compute_instance.single_node[0].network_interface[0].network_ip : null
}

output "cluster_ui_url" {
  description = "URL to access the Rama Cluster UI"
  value       = var.single_node ? "http://${google_compute_instance.single_node[0].network_interface[0].access_config[0].nat_ip}:8888" : "http://${google_compute_instance.conductor[0].network_interface[0].access_config[0].nat_ip}:8888"
}

output "ssh_command_conductor" {
  description = "SSH command to connect to conductor"
  value       = var.single_node ? null : "gcloud compute ssh ${var.username}@${google_compute_instance.conductor[0].name} --zone=${var.zone}"
}

output "ssh_command_single_node" {
  description = "SSH command to connect to single node"
  value       = var.single_node ? "gcloud compute ssh ${var.username}@${google_compute_instance.single_node[0].name} --zone=${var.zone}" : null
}
