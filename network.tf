resource "google_compute_network" "portal_vpc" {
  name                    = "gcp-user-portal-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  depends_on = [google_project_service.required]
}

resource "google_compute_subnetwork" "frontend" {
  name                     = "frontend-public-subnet"
  region                   = var.region
  network                  = google_compute_network.portal_vpc.id
  ip_cidr_range            = "10.0.1.0/24"
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "backend" {
  name                     = "backend-private-subnet"
  region                   = var.region
  network                  = google_compute_network.portal_vpc.id
  ip_cidr_range            = "10.0.2.0/24"
  private_ip_google_access = true
}

resource "google_compute_router" "router" {
  name    = "gcp-user-portal-router"
  region  = var.region
  network = google_compute_network.portal_vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "gcp-user-portal-nat"
  region                             = var.region
  router                             = google_compute_router.router.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.backend.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
