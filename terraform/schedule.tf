# Stops the servers every night, so a forgotten lab does not run up a bill.

data "google_project" "lab" {
  project_id = var.project_id
}

# Google's own Compute Engine account does the stopping, so it needs this role.
resource "google_project_iam_member" "nightly_stop" {
  project = var.project_id
  role    = "roles/compute.instanceAdmin.v1"
  member  = "serviceAccount:service-${data.google_project.lab.number}@compute-system.iam.gserviceaccount.com"
}

resource "google_compute_resource_policy" "nightly_stop" {
  name   = "nightly-stop"
  region = var.region

  instance_schedule_policy {
    vm_stop_schedule {
      schedule = var.nightly_stop
    }
    time_zone = "America/New_York"
  }

  depends_on = [google_project_iam_member.nightly_stop]
}
