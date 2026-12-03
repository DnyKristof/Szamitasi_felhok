locals {
  oci_has_config  = fileexists(pathexpand("~/.oci/config"))
  oci_compartment = var.oci_compartment_ocid != "" ? var.oci_compartment_ocid : var.oci_tenancy_ocid
  oci_is_flex     = endswith(var.oci_shape, ".Flex")
}

data "oci_identity_availability_domains" "ads" {
  count          = var.enable_oci ? 1 : 0
  compartment_id = var.oci_tenancy_ocid
}

data "oci_core_images" "ubuntu" {
  count                    = var.enable_oci ? 1 : 0
  compartment_id           = local.oci_compartment
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.oci_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "oci_core_vcn" "k3s" {
  count          = var.enable_oci ? 1 : 0
  compartment_id = local.oci_compartment
  cidr_blocks    = [var.oci_vcn_cidr]
  display_name   = var.cluster_name
  dns_label      = "k3s"
}

resource "oci_core_internet_gateway" "k3s" {
  count          = var.enable_oci ? 1 : 0
  compartment_id = local.oci_compartment
  vcn_id         = oci_core_vcn.k3s[0].id
  display_name   = var.cluster_name
}

resource "oci_core_route_table" "k3s" {
  count          = var.enable_oci ? 1 : 0
  compartment_id = local.oci_compartment
  vcn_id         = oci_core_vcn.k3s[0].id
  display_name   = var.cluster_name

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.k3s[0].id
  }
}

resource "oci_core_security_list" "k3s" {
  count          = var.enable_oci ? 1 : 0
  compartment_id = local.oci_compartment
  vcn_id         = oci_core_vcn.k3s[0].id
  display_name   = var.cluster_name

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  ingress_security_rules {
    description = "SSH from admin"
    source      = var.admin_cidr
    protocol    = "6"
    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    description = "Tailscale direct connections (avoids DERP relays)"
    source      = "0.0.0.0/0"
    protocol    = "17"
    udp_options {
      min = 41641
      max = 41641
    }
  }

  ingress_security_rules {
    description = "Path MTU discovery"
    source      = "0.0.0.0/0"
    protocol    = "1"
    icmp_options {
      type = 3
      code = 4
    }
  }
}

resource "oci_core_subnet" "k3s" {
  count             = var.enable_oci ? 1 : 0
  compartment_id    = local.oci_compartment
  vcn_id            = oci_core_vcn.k3s[0].id
  cidr_block        = cidrsubnet(var.oci_vcn_cidr, 8, 0)
  display_name      = var.cluster_name
  dns_label         = "public"
  route_table_id    = oci_core_route_table.k3s[0].id
  security_list_ids = [oci_core_security_list.k3s[0].id]
}

resource "oci_core_instance" "oci" {
  count               = var.enable_oci ? 1 : 0
  compartment_id      = local.oci_compartment
  availability_domain = data.oci_identity_availability_domains.ads[0].availability_domains[var.oci_availability_domain_index].name
  display_name        = local.nodes.oci.hostname
  shape               = var.oci_shape

  dynamic "shape_config" {
    for_each = local.oci_is_flex ? [1] : []
    content {
      ocpus         = var.oci_ocpus
      memory_in_gbs = var.oci_memory_gb
    }
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.k3s[0].id
    assign_public_ip = true
    hostname_label   = replace(local.nodes.oci.hostname, "-", "")
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu[0].images[0].id
    boot_volume_size_in_gbs = var.oci_disk_size_gb
  }

  metadata = {
    ssh_authorized_keys = join("\n", local.ssh_keys)
    user_data           = base64encode(local.user_data["oci"])
  }

  lifecycle {
    ignore_changes = [source_details[0].source_id]
  }
}
