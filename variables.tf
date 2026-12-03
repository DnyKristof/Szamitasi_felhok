#  Cluster 
variable "cluster_name" {
  type    = string
  default = "k3s-multicloud"
}

variable "init_node" {
  description = "Key of the node that bootstraps etcd (--cluster-init); the others join it"
  type        = string
  default     = "pmx"
}

variable "k3s_channel" {
  description = "k3s release channel, used when k3s_version is empty"
  type        = string
  default     = "stable"
}

variable "k3s_version" {
  description = "Pin an exact k3s version (e.g. v1.33.5+k3s1); empty = latest on k3s_channel"
  type        = string
  default     = ""
}

variable "k3s_disable" {
  description = "Packaged k3s components to disable"
  type        = list(string)
  default     = ["traefik"]
}

variable "ssh_public_key_file" {
  description = "Public keys (one per line) installed for the toor user on every node"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "admin_cidr" {
  description = "Source allowed to SSH to the cloud nodes' public IPs, e.g. \"203.0.113.7/32\". Everything else goes over Tailscale."
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0))
    error_message = "admin_cidr must be a valid CIDR."
  }
}

variable "benchmark_access" {
  description = "Allow ICMP echo and iperf3 (TCP 5201) to the cloud nodes' public IPs from admin_cidr and the other cloud node, for overlay-vs-public measurements"
  type        = bool
  default     = false
}

#  Tailscale 
variable "tailscale_auth_key" {
  description = "Reusable Tailscale auth key (tskey-auth-...)"
  type        = string
  sensitive   = true
}

variable "tailscale_tags" {
  description = "Tags to advertise, e.g. [\"tag:k3s\"]; the auth key must be allowed to use them"
  type        = list(string)
  default     = []
}

variable "tailscale_ssh" {
  description = "Enable Tailscale SSH on the nodes"
  type        = bool
  default     = true
}

#  Proxmox 
variable "proxmox_endpoint" {
  description = "Proxmox VE API URL, e.g. https://192.168.1.10:8006"
  type        = string
  sensitive   = true
}

variable "proxmox_username" {
  type      = string
  sensitive = true
}

variable "proxmox_password" {
  type      = string
  sensitive = true
}

variable "proxmox_ssh_username" {
  description = "SSH user on the Proxmox host (needed to upload the cloud-init snippet)"
  type        = string
  default     = "root"
}

variable "proxmox_ssh_private_key_file" {
  type    = string
  default = "~/.ssh/id_rsa"
}

variable "proxmox_vm" {
  type = object({
    node_name    = string
    vm_id        = number
    template_id  = number
    ip           = string
    gateway      = string
    cores        = number
    memory_mb    = number
    disk_size_gb = number
  })
  default = {
    node_name    = "proxmox"
    vm_id        = 320
    template_id  = 9999
    ip           = "192.168.1.209/24"
    gateway      = "192.168.1.1"
    cores        = 4
    memory_mb    = 8192
    disk_size_gb = 64
  }
}

variable "proxmox_datastore_id" {
  description = "Datastore for the VM disk"
  type        = string
  default     = "local-lvm"
}

variable "proxmox_snippets_datastore_id" {
  description = "Datastore with the 'snippets' content type enabled"
  type        = string
  default     = "wdred1"
}

variable "proxmox_bridge" {
  type    = string
  default = "vmbr0"
}

#  AWS (Learner Lab) 
variable "aws_region" {
  description = "Learner Lab allows us-east-1 and us-west-2"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  type    = string
  default = "default"
}

variable "aws_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "aws_disk_size_gb" {
  type    = number
  default = 30
}

variable "aws_vpc_cidr" {
  type    = string
  default = "10.30.0.0/16"
}

#  Oracle Cloud (Always Free) 
variable "enable_oci" {
  description = "Create the OCI node; set false to run the cluster without Oracle"
  type        = bool
  default     = true
}

variable "oci_config_profile" {
  description = "Profile in ~/.oci/config"
  type        = string
  default     = "DEFAULT"
}

variable "oci_region" {
  description = "Your OCI home region (Always Free resources only exist there), e.g. eu-frankfurt-1"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_oci || var.oci_region != ""
    error_message = "oci_region is required when enable_oci = true."
  }
}

variable "oci_tenancy_ocid" {
  description = "tenancy= value from ~/.oci/config"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_oci || var.oci_tenancy_ocid != ""
    error_message = "oci_tenancy_ocid is required when enable_oci = true."
  }
}

variable "oci_compartment_ocid" {
  description = "Compartment to create resources in; empty = root compartment (tenancy)"
  type        = string
  default     = ""
}

variable "oci_availability_domain_index" {
  description = "Try another AD if you get 'Out of host capacity'"
  type        = number
  default     = 0
}

variable "oci_shape" {
  type    = string
  default = "VM.Standard.A1.Flex"
}

variable "oci_ocpus" {
  description = "Always Free covers 4 OCPUs and 24 GB in total across A1 instances"
  type        = number
  default     = 2
}

variable "oci_memory_gb" {
  type    = number
  default = 12
}

variable "oci_disk_size_gb" {
  description = "Always Free covers 200 GB of block storage in total"
  type        = number
  default     = 50
}

variable "oci_vcn_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

#  Google Cloud 
variable "enable_gcp" {
  description = "Create the GCP node; set false to run the cluster without Google Cloud"
  type        = bool
  default     = true
}

variable "gcp_project_id" {
  type    = string
  default = ""

  validation {
    condition     = !var.enable_gcp || var.gcp_project_id != ""
    error_message = "gcp_project_id is required when enable_gcp = true."
  }
}

variable "gcp_region" {
  type    = string
  default = "europe-west3"
}

variable "gcp_zone" {
  type    = string
  default = "europe-west3-a"
}

variable "gcp_machine_type" {
  description = "e2-micro is Always Free but has 1 GB RAM, too little for a k3s server with etcd"
  type        = string
  default     = "e2-medium"
}

variable "gcp_disk_size_gb" {
  type    = number
  default = 30
}

variable "gcp_subnet_cidr" {
  type    = string
  default = "10.50.0.0/24"
}
