# Every rule is logged. Lower priority number wins.

locals {
  iap_range = "35.235.240.0/20" # Google's fixed range for IAP tunnels
}

# --- Traffic in ---

resource "google_compute_firewall" "iap_to_scanners" {
  name          = "iap-to-scanners"
  network       = google_compute_network.lab.id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = [local.iap_range]
  target_tags   = ["scanner"]

  allow {
    protocol = "tcp"
    ports    = ["22", "8834", "9392", "3780"] # SSH, Nessus, OpenVAS, Rapid7
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "iap_to_targets" {
  name          = "iap-to-targets"
  network       = google_compute_network.lab.id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = [local.iap_range]
  target_tags   = ["target"]

  allow {
    protocol = "tcp"
    ports    = ["22", "3389"] # SSH, Remote Desktop
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "scanners_to_targets" {
  name          = "scanners-to-targets"
  network       = google_compute_network.lab.id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = [var.scanner_subnet_cidr]
  target_tags   = ["target"]

  allow {
    protocol = "all"
  }

  log_config {
    metadata = "EXCLUDE_ALL_METADATA" # a full scan makes a lot of log lines
  }
}

resource "google_compute_firewall" "deny_all_in" {
  name          = "deny-all-in"
  network       = google_compute_network.lab.id
  direction     = "INGRESS"
  priority      = 65000
  source_ranges = ["0.0.0.0/0"]

  deny {
    protocol = "all"
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

# --- Traffic out from targets ---

# Always on, even in a patch window: targets never start connections inside the lab.
resource "google_compute_firewall" "targets_deny_internal_out" {
  name               = "targets-deny-internal-out"
  network            = google_compute_network.lab.id
  direction          = "EGRESS"
  priority           = 900
  destination_ranges = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
  target_tags        = ["target"]

  deny {
    protocol = "all"
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

# Only while patch_window is true.
resource "google_compute_firewall" "targets_web_out" {
  count              = var.patch_window ? 1 : 0
  name               = "targets-web-out"
  network            = google_compute_network.lab.id
  direction          = "EGRESS"
  priority           = 1000
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["target"]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_firewall" "targets_deny_all_out" {
  name               = "targets-deny-all-out"
  network            = google_compute_network.lab.id
  direction          = "EGRESS"
  priority           = 2000
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["target"]

  deny {
    protocol = "all"
  }

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}

# --- Who may use the IAP tunnel ---

resource "google_project_iam_member" "iap_admin" {
  project = var.project_id
  role    = "roles/iap.tunnelResourceAccessor"
  member  = "user:${var.admin_email}"
}
