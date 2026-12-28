# New, supported servers that take over from the out-of-support ones.
variable "replacements" {
  description = "Names of the new Debian 13 servers."
  type        = list(string)
  default     = []
}

resource "google_compute_instance" "replacement" {
  for_each                  = toset(var.replacements)
  name                      = each.key
  zone                      = var.zone
  machine_type              = "e2-small"
  tags                      = ["target"]
  labels                    = { purpose = "vuln-lab-simulation" }
  resource_policies         = [google_compute_resource_policy.nightly_stop.id]
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-13"
      size  = 20
      type  = "pd-balanced"
    }
  }

  # No external IP and no service account.
  network_interface {
    subnetwork = google_compute_subnetwork.targets.id
  }

  lifecycle {
    # The image name moves when Debian publishes a new one. Do not rebuild for that.
    ignore_changes = [metadata, boot_disk[0].initialize_params[0].image]
  }

  depends_on = [
    google_compute_firewall.targets_deny_all_out,
    google_compute_firewall.targets_deny_internal_out,
    google_compute_firewall.deny_all_in,
    google_project_iam_member.nightly_stop,
  ]
}
