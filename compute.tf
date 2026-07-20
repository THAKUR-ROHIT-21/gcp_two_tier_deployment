resource "random_password" "jwt_secret" {
  length  = 48
  special = false
}

resource "google_compute_address" "frontend" {
  name   = "gcp-user-portal-public-ip"
  region = var.region

  depends_on = [google_project_service.required]
}

resource "google_compute_instance" "backend" {
  name         = "gcp-user-portal-backend"
  zone         = var.zone
  machine_type = var.backend_machine_type
  tags         = ["backend-server"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 30
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.backend.id
    network_ip = "10.0.2.10"
  }

  metadata = {
    enable-oslogin = "FALSE"
    ssh-keys       = "${var.ssh_username}:${tls_private_key.portal.public_key_openssh}"
  }

  metadata_startup_script = templatefile("${path.module}/scripts/backend-startup.sh", {
    app_py_b64       = filebase64("${path.module}/gcp-two-tier-user-portal/backend/app.py")
    seed_py_b64      = filebase64("${path.module}/gcp-two-tier-user-portal/backend/seed.py")
    requirements_b64 = filebase64("${path.module}/gcp-two-tier-user-portal/backend/requirements.txt")
    jwt_secret       = random_password.jwt_secret.result
  })

  service_account {
    scopes = ["cloud-platform"]
  }

  depends_on = [
    google_compute_router_nat.nat,
    google_project_service.required,
    local_sensitive_file.ssh_private_key
  ]
}

resource "google_compute_instance" "frontend" {
  name         = "gcp-user-portal-frontend"
  zone         = var.zone
  machine_type = var.frontend_machine_type
  tags         = ["frontend-server"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 15
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.frontend.id
    network_ip = "10.0.1.10"

    access_config {
      nat_ip = google_compute_address.frontend.address
    }
  }

  metadata = {
    enable-oslogin = "FALSE"
    ssh-keys       = "${var.ssh_username}:${tls_private_key.portal.public_key_openssh}"
    backend-ip     = google_compute_instance.backend.network_interface[0].network_ip
  }

  metadata_startup_script = templatefile("${path.module}/scripts/frontend-startup.sh", {
    index_html_b64 = filebase64("${path.module}/gcp-two-tier-user-portal/frontend/index.html")
    app_js_b64     = filebase64("${path.module}/gcp-two-tier-user-portal/frontend/app.js")
    style_css_b64  = filebase64("${path.module}/gcp-two-tier-user-portal/frontend/style.css")
    backend_ip     = google_compute_instance.backend.network_interface[0].network_ip
  })

  service_account {
    scopes = ["cloud-platform"]
  }

  depends_on = [google_compute_instance.backend]
}
