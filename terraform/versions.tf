# Lab simulation. Private project, fake data only.
terraform {
  required_version = ">= 1.11"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
    # Generates the scansvc password without storing it in code or state.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # Bucket name comes from backend.hcl, written by scripts/bootstrap.sh.
  backend "gcs" {
    prefix = "lab"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
