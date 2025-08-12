terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project     = "iaas-terraform-468809"
  region      = "us-central1"
  credentials = file("key.json")
}

resource "google_compute_network" "vpc" {
  name                    = "devops-vpc"
  auto_create_subnetworks = true
}

resource "google_compute_firewall" "allow-traffic" {
  name    = "allow-custom"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80", "443", "9090"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_instance" "vm" {
  name         = "devops-vm"
  machine_type = "e2-medium"
  zone         = "us-central1-a"

  boot_disk {
  initialize_params {
    image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
  }
}


  network_interface {
    network = google_compute_network.vpc.name
    access_config {}
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io
    systemctl enable docker
    systemctl start docker
  EOT

  tags = ["devops", "terraform", "gcp"]
}

