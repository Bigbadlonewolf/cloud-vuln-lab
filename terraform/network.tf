# One private network, two subnets, no peering.

resource "google_compute_network" "lab" {
  name                    = "lab-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "scanners" {
  name          = "scanners"
  network       = google_compute_network.lab.id
  region        = var.region
  ip_cidr_range = var.scanner_subnet_cidr
}

resource "google_compute_subnetwork" "targets" {
  name          = "targets"
  network       = google_compute_network.lab.id
  region        = var.region
  ip_cidr_range = var.target_subnet_cidr
}

resource "google_compute_router" "lab" {
  name    = "lab-router"
  network = google_compute_network.lab.id
  region  = var.region
}

# Scanners always have internet, for vulnerability feed updates.
resource "google_compute_router_nat" "scanners" {
  name                               = "nat-scanners"
  router                             = google_compute_router.lab.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.scanners.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

# Targets have internet only while patch_window is true.
resource "google_compute_router_nat" "targets" {
  count                              = var.patch_window ? 1 : 0
  name                               = "nat-targets"
  router                             = google_compute_router.lab.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.targets.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

# Private DNS. Seen only inside lab-vpc. Public DNS and mail records are not touched.
resource "google_dns_managed_zone" "lab" {
  name        = "lab-private"
  dns_name    = "lab.bigbadlonewolf.com."
  description = "Lab simulation, private zone"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.lab.id
    }
  }
}
