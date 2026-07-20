resource "google_compute_firewall" "frontend_http" {
  name    = "allow-frontend-http"
  network = google_compute_network.portal_vpc.name

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["frontend-server"]

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_firewall" "frontend_ssh" {
  name    = "allow-frontend-ssh"
  network = google_compute_network.portal_vpc.name

  direction     = "INGRESS"
  source_ranges = [var.admin_cidr]
  target_tags   = ["frontend-server"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "frontend_to_backend" {
  name    = "allow-frontend-to-backend"
  network = google_compute_network.portal_vpc.name

  direction   = "INGRESS"
  source_tags = ["frontend-server"]
  target_tags = ["backend-server"]

  allow {
    protocol = "tcp"
    ports    = ["22", "5000", "27017"]
  }
}

resource "google_compute_firewall" "internal_icmp" {
  name    = "allow-internal-icmp"
  network = google_compute_network.portal_vpc.name

  direction     = "INGRESS"
  source_ranges = ["10.0.1.0/24", "10.0.2.0/24"]

  allow {
    protocol = "icmp"
  }
}
