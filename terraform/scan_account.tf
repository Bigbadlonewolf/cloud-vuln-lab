# scansvc: one local account on each target, for credentialed scans only.
# Lab simulation. All five servers share one password (Lanre's decision,
# 2026-12-26). Trade-off: whoever breaks into one server can reach the others
# from the scanner network. Accepted for a short, isolated lab.
#
# The password is generated for one run and written straight to Secret Manager.
# It is not stored in this code, in outputs or in Terraform state.

locals {
  linux_targets   = toset(["mail", "web", "database", "file"])
  windows_targets = toset(["payroll"])
  all_targets     = setunion(local.linux_targets, local.windows_targets)

  # Attached to each server as its startup script in Phase 2.
  scansvc_linux_script = {
    for t in local.linux_targets : t => templatefile("${path.module}/setup/scansvc-linux.sh.tftpl", {
      secret_url   = "https://secretmanager.googleapis.com/v1/projects/${var.project_id}/secrets/scansvc/versions/latest:access"
      scanner_cidr = var.scanner_subnet_cidr
      version      = var.scansvc_password_version
    })
  }
  scansvc_windows_script = {
    for t in local.windows_targets : t => templatefile("${path.module}/setup/scansvc-windows.ps1.tftpl", {
      secret_url   = "https://secretmanager.googleapis.com/v1/projects/${var.project_id}/secrets/scansvc/versions/latest:access"
      scanner_cidr = var.scanner_subnet_cidr
      version      = var.scansvc_password_version
    })
  }
}

ephemeral "random_password" "scansvc" {
  length           = 24
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "-_.!"
}

resource "google_secret_manager_secret" "scansvc" {
  project   = var.project_id
  secret_id = "scansvc"
  labels    = { purpose = "lab-credentialed-scan" }

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }
}

resource "google_secret_manager_secret_version" "scansvc" {
  secret                 = google_secret_manager_secret.scansvc.id
  secret_data_wo         = ephemeral.random_password.scansvc.result
  secret_data_wo_version = var.scansvc_password_version
}

# One identity per target, with no project permissions.
resource "google_service_account" "target" {
  for_each     = local.all_targets
  project      = var.project_id
  account_id   = "target-${each.key}"
  display_name = "Lab target ${each.key} (no project roles)"
}

# Targets can read this one password, and only during the build.
resource "google_secret_manager_secret_iam_member" "scansvc_read" {
  for_each  = var.build_mode ? local.all_targets : toset([])
  project   = var.project_id
  secret_id = google_secret_manager_secret.scansvc.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.target[each.key].email}"
}
