resource "proxmox_virtual_environment_file" "pmx_user_data" {
  content_type = "snippets"
  datastore_id = var.proxmox_snippets_datastore_id
  node_name    = var.proxmox_vm.node_name

  source_raw {
    data      = local.user_data["pmx"]
    file_name = "${local.nodes.pmx.hostname}-user-data.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "pmx" {
  name        = local.nodes.pmx.hostname
  description = "k3s server, ${var.cluster_name}"
  tags        = ["k3s", "control", "worker", var.cluster_name]
  node_name   = var.proxmox_vm.node_name
  vm_id       = var.proxmox_vm.vm_id
  on_boot     = true

  clone {
    vm_id        = var.proxmox_vm.template_id
    full         = true
    datastore_id = var.proxmox_datastore_id
    retries      = 5
  }

  cpu {
    cores = var.proxmox_vm.cores
    type  = "host"
  }

  memory {
    dedicated = var.proxmox_vm.memory_mb
  }

  disk {
    interface    = "scsi0"
    datastore_id = var.proxmox_datastore_id
    size         = var.proxmox_vm.disk_size_gb
  }

  network_device {
    bridge = var.proxmox_bridge
  }

  initialization {
    datastore_id      = var.proxmox_datastore_id
    user_data_file_id = proxmox_virtual_environment_file.pmx_user_data.id

    ip_config {
      ipv4 {
        address = var.proxmox_vm.ip
        gateway = var.proxmox_vm.gateway
      }
    }
  }

  operating_system {
    type = "l26"
  }
}
