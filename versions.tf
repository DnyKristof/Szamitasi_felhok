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
# so when OCI is disabled it gets placeholder IDs and a throwaway key (never stored in state).
ephemeral "tls_private_key" "oci_placeholder" {
  count     = var.enable_oci ? 0 : 1
  algorithm = "RSA"
}

provider "oci" {
  config_file_profile = var.enable_oci ? var.oci_config_profile : null
  region              = var.enable_oci ? var.oci_region : "eu-frankfurt-1"
  tenancy_ocid        = var.enable_oci ? null : "ocid1.tenancy.oc1..disabled"
  user_ocid           = var.enable_oci ? null : "ocid1.user.oc1..disabled"
  fingerprint         = var.enable_oci ? null : "00:00:00:00:00:00:00:00:00:00:00:00:00:00:00:00"
  private_key         = one(ephemeral.tls_private_key.oci_placeholder[*].private_key_pem)
}
