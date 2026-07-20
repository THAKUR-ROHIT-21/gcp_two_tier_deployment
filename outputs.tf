output "website_url" {
  description = "Open this URL in your browser"
  value       = "http://${google_compute_address.frontend.address}"
}

output "health_check_url" {
  value = "http://${google_compute_address.frontend.address}/api/health"
}

output "frontend_external_ip" {
  value = google_compute_address.frontend.address
}

output "frontend_private_ip" {
  value = google_compute_instance.frontend.network_interface[0].network_ip
}

output "backend_private_ip" {
  value = google_compute_instance.backend.network_interface[0].network_ip
}

output "ssh_private_key" {
  value = abspath(local_sensitive_file.ssh_private_key.filename)
}

output "frontend_ssh_command" {
  value = "ssh -i ${abspath(local_sensitive_file.ssh_private_key.filename)} ${var.ssh_username}@${google_compute_address.frontend.address}"
}

output "backend_ssh_command" {
  value = "ssh -i ${abspath(local_sensitive_file.ssh_private_key.filename)} -J ${var.ssh_username}@${google_compute_address.frontend.address} ${var.ssh_username}@10.0.2.10"
}

output "mongodb_tunnel_command" {
  value = "ssh -i ${abspath(local_sensitive_file.ssh_private_key.filename)} -N -L 27017:10.0.2.10:27017 ${var.ssh_username}@${google_compute_address.frontend.address}"
}

output "mongodb_local_uri" {
  value = "mongodb://127.0.0.1:27017/gcp_user_portal"
}
