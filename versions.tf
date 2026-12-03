terraform {
  required_version = ">= 1.6"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.78.1"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    oci = {
      source  = "oracle/oci"
      version = "~> 7.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.1"
    }
  }
}

provider "proxmox" {
  endpoint = var.proxmox_endpoint
  username = var.proxmox_username
  password = var.proxmox_password
  insecure = true

  # The Proxmox API cannot upload snippets, so the provider writes the cloud-init file over SSH.
  ssh {
    username    = var.proxmox_ssh_username
    private_key = file(pathexpand(var.proxmox_ssh_private_key_file))
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      k3s-cluster = var.cluster_name
    }
  }
}

# The OCI provider fails without valid-looking credentials even if no OCI resources exist,
# so without ~/.oci/config it gets placeholder IDs and a throwaway key (never stored in state).
ephemeral "tls_private_key" "oci_placeholder" {
  count     = local.oci_has_config ? 0 : 1
  algorithm = "RSA"
}

provider "oci" {
  config_file_profile = local.oci_has_config ? var.oci_config_profile : null
  region              = var.oci_region != "" ? var.oci_region : (local.oci_has_config ? null : "eu-frankfurt-1")
  tenancy_ocid        = local.oci_has_config ? null : "ocid1.tenancy.oc1..disabled"
  user_ocid           = local.oci_has_config ? null : "ocid1.user.oc1..disabled"
  fingerprint         = local.oci_has_config ? null : "00:00:00:00:00:00:00:00:00:00:00:00:00:00:00:00"
  private_key         = one(ephemeral.tls_private_key.oci_placeholder[*].private_key_pem)
}

provider "google" {
  project = var.enable_gcp ? var.gcp_project_id : null
  region  = var.gcp_region
  zone    = var.gcp_zone
  # Without credentials the provider fails even when no GCP resources exist.
  access_token = var.enable_gcp ? null : "disabled"

  default_labels = {
    managed-by  = "terraform"
    k3s-cluster = var.cluster_name
  }
}
