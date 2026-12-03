data "google_compute_image" "ubuntu" {
  count   = var.enable_gcp ? 1 : 0
  family  = "ubuntu-2404-lts-amd64"
  project = "ubuntu-os-cloud"
}

resource "google_compute_network" "k3s" {
  count                   = var.enable_gcp ? 1 : 0
  name                    = var.cluster_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "k3s" {
  count         = var.enable_gcp ? 1 : 0
  name          = var.cluster_name
  network       = google_compute_network.k3s[0].id
  region        = var.gcp_region
  ip_cidr_range = var.gcp_subnet_cidr
}

resource "google_compute_firewall" "ssh" {
  count         = var.enable_gcp ? 1 : 0
  name          = "${var.cluster_name}-ssh"
  network       = google_compute_network.k3s[0].id
  description   = "SSH from admin"
  source_ranges = [var.admin_cidr]
  target_tags   = ["k3s"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "tailscale" {
  count         = var.enable_gcp ? 1 : 0
  name          = "${var.cluster_name}-tailscale"
  network       = google_compute_network.k3s[0].id
  description   = "Tailscale direct connections (avoids DERP relays)"
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["k3s"]

  allow {
    protocol = "udp"
    ports    = ["41641"]
  }
}

resource "google_compute_firewall" "benchmark" {
  count         = var.enable_gcp && var.benchmark_access ? 1 : 0
  name          = "${var.cluster_name}-benchmark"
  network       = google_compute_network.k3s[0].id
  description   = "Benchmark: ping and iperf3 from admin and the AWS node"
  source_ranges = [var.admin_cidr, "${aws_instance.aws.public_ip}/32"]
  target_tags   = ["k3s"]

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["5201"]
  }
}

resource "google_compute_instance" "gcp" {
  count        = var.enable_gcp ? 1 : 0
  name         = local.nodes.gcp.hostname
  machine_type = var.gcp_machine_type
  zone         = var.gcp_zone
  tags         = ["k3s"]

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu[0].self_link
      size  = var.gcp_disk_size_gb
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.k3s[0].id
    access_config {}
  }

  metadata = {
    user-data = local.user_data["gcp"]
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image]
  }
}
