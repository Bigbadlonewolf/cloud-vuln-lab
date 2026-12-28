# The five target servers. Each one exists only if its name is in var.servers.
# Setup scripts run at first boot and mark themselves done. They need
# patch_window=true and build_mode=true while building.

locals {
  server_specs = {
    mail     = { image = "projects/debian-cloud/global/images/${var.debian9_image}", type = "e2-small", disk = 20, disk_type = "pd-standard" }
    web      = { image = "projects/debian-cloud/global/images/${var.debian9_image}", type = "e2-small", disk = 20, disk_type = "pd-standard" }
    file     = { image = "projects/debian-cloud/global/images/${var.debian9_image}", type = "e2-small", disk = 20, disk_type = "pd-standard" }
    database = { image = "projects/debian-cloud/global/images/${var.debian11_image}", type = "e2-small", disk = 20, disk_type = "pd-standard" }
    payroll  = { image = "projects/windows-cloud/global/images/${var.windows_image}", type = "e2-medium", disk = 50, disk_type = "pd-balanced" }
  }

  setup_metadata = merge(
    { for t in local.linux_targets : t => {
      startup-script = join("\n", [
        file("${path.module}/setup/common.sh"),
        file("${path.module}/setup/${t}.sh"),
        file("${path.module}/setup/run.sh"),
        local.scansvc_linux_script[t],
      ])
    } },
    { for t in local.windows_targets : t => {
      windows-startup-script-ps1 = join("\n", [
        file("${path.module}/setup/${t}.ps1"),
        local.scansvc_windows_script[t],
      ])
    } },
  )
}

resource "google_compute_instance" "target" {
  for_each                  = { for k, v in local.server_specs : k => v if contains(var.servers, k) }
  name                      = each.key
  zone                      = var.zone
  machine_type              = each.value.type
  tags                      = ["target"]
  labels                    = { purpose = "vuln-lab-simulation" }
  resource_policies         = [google_compute_resource_policy.nightly_stop.id]
  allow_stopping_for_update = true
  metadata                  = local.setup_metadata[each.key]

  boot_disk {
    initialize_params {
      image = each.value.image
      size  = each.value.disk
      type  = each.value.disk_type
    }
  }

  # No external IP.
  network_interface {
    subnetwork = google_compute_subnetwork.targets.id
  }

  # Its own identity, with no project roles.
  service_account {
    email  = google_service_account.target[each.key].email
    scopes = ["cloud-platform"]
  }

  lifecycle {
    # Added by gcloud when you log in.
    ignore_changes = [metadata["ssh-keys"], metadata["windows-keys"]]

    precondition {
      condition     = !endswith(each.value.image, "/")
      error_message = "Run scripts/pick-images.sh first."
    }
  }

  depends_on = [
    google_compute_firewall.targets_deny_all_out,
    google_compute_firewall.targets_deny_internal_out,
    google_compute_firewall.deny_all_in,
    google_compute_firewall.targets_web_out,
    google_compute_router_nat.targets,
    google_secret_manager_secret_version.scansvc,
    google_project_iam_member.nightly_stop,
  ]
}

resource "google_dns_record_set" "target" {
  for_each     = google_compute_instance.target
  managed_zone = google_dns_managed_zone.lab.name
  name         = "${each.key}.${google_dns_managed_zone.lab.dns_name}"
  type         = "A"
  ttl          = 300
  rrdatas      = [each.value.network_interface[0].network_ip]
}
