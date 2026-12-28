# The two scanner servers. Each exists only if its name is in var.scanners.
# Licenses and activation codes are entered by hand in the browser, never here.

variable "scanners" {
  description = "Which scanner servers exist. Kept in lab.auto.tfvars."
  type        = set(string)
  default     = []

  validation {
    condition     = length(setsubtract(var.scanners, ["scanner-1", "scanner-2"])) == 0
    error_message = "Allowed names: scanner-1, scanner-2."
  }
}

variable "scanner_build" {
  description = "true only while scanners are being built. Lets each one read its own admin password."
  type        = bool
  default     = false
}

locals {
  # Sizes: Rapid7 asks for 4 CPUs and 16 GB. OpenVAS recommends 4 CPUs, 8 GB and 60 GB of disk.
  scanner_specs = {
    scanner-1 = { type = "e2-standard-4", disk = 100, secret = "openvas-admin" } # Nessus, OpenVAS, Ansible
    scanner-2 = { type = "e2-standard-4", disk = 200, secret = "rapid7-admin" }  # Rapid7 InsightVM
  }
}

ephemeral "random_password" "scanner_admin" {
  for_each         = local.scanner_specs
  length           = 20
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "-_.!"
}

resource "google_secret_manager_secret" "scanner_admin" {
  for_each  = local.scanner_specs
  secret_id = each.value.secret
  labels    = { purpose = "lab-scanner-admin" }

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }
}

resource "google_secret_manager_secret_version" "scanner_admin" {
  for_each               = local.scanner_specs
  secret                 = google_secret_manager_secret.scanner_admin[each.key].id
  secret_data_wo         = ephemeral.random_password.scanner_admin[each.key].result
  secret_data_wo_version = 1
}

# One identity per scanner, with no project permissions.
resource "google_service_account" "scanner" {
  for_each     = local.scanner_specs
  account_id   = each.key
  display_name = "Lab ${each.key} (no project roles)"
}

resource "google_secret_manager_secret_iam_member" "scanner_read" {
  for_each  = var.scanner_build ? local.scanner_specs : {}
  secret_id = google_secret_manager_secret.scanner_admin[each.key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.scanner[each.key].email}"
}

resource "google_compute_instance" "scanner" {
  for_each                  = { for k, v in local.scanner_specs : k => v if contains(var.scanners, k) }
  name                      = each.key
  zone                      = var.zone
  machine_type              = each.value.type
  tags                      = ["scanner"]
  labels                    = { purpose = "vuln-lab-simulation" }
  resource_policies         = [google_compute_resource_policy.nightly_stop.id]
  allow_stopping_for_update = true

  metadata = {
    startup-script = join("\n", [
      file("${path.module}/setup/common.sh"),
      file("${path.module}/setup/scanner-common.sh"),
      file("${path.module}/setup/${each.key}.sh"),
      file("${path.module}/setup/run.sh"),
    ])
  }

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = each.value.disk
      type  = "pd-balanced"
    }
  }

  # No external IP. Internet out goes through the scanner NAT only.
  network_interface {
    subnetwork = google_compute_subnetwork.scanners.id
  }

  service_account {
    email  = google_service_account.scanner[each.key].email
    scopes = ["cloud-platform"]
  }

  lifecycle {
    ignore_changes = [metadata["ssh-keys"]]
  }

  depends_on = [
    google_compute_firewall.deny_all_in,
    google_compute_router_nat.scanners,
    google_secret_manager_secret_version.scanner_admin,
    google_project_iam_member.nightly_stop,
  ]
}

resource "google_dns_record_set" "scanner" {
  for_each     = google_compute_instance.scanner
  managed_zone = google_dns_managed_zone.lab.name
  name         = "${each.key}.${google_dns_managed_zone.lab.dns_name}"
  type         = "A"
  ttl          = 300
  rrdatas      = [each.value.network_interface[0].network_ip]
}

output "scanner_ips" {
  value = { for k, v in google_compute_instance.scanner : k => v.network_interface[0].network_ip }
}
