# Temporary clean servers, used only to prove the isolation.
# Nothing vulnerable is installed. Removed when isolation_test is false.

locals {
  test_vms = var.isolation_test ? {
    test-scanner  = { subnet = google_compute_subnetwork.scanners.id, tag = "scanner" }
    test-target-a = { subnet = google_compute_subnetwork.targets.id, tag = "target" }
    test-target-b = { subnet = google_compute_subnetwork.targets.id, tag = "target" }
  } : {}
}

resource "google_compute_instance" "test" {
  for_each     = local.test_vms
  name         = each.key
  zone         = var.zone
  machine_type = "e2-micro"
  tags         = [each.value.tag]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
      type  = "pd-standard"
    }
  }

  # No access_config block, so no external IP. No service_account block, so no permissions.
  network_interface {
    subnetwork = each.value.subnet
  }

  # A second open port, to show scanners reach more than SSH.
  metadata_startup_script = "mkdir -p /srv/test && cd /srv/test && nohup python3 -m http.server 8080 >/dev/null 2>&1 &"

  shielded_instance_config {
    enable_secure_boot = true
  }
}
