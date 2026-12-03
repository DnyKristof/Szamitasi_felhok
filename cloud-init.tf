resource "random_password" "k3s_token" {
  length  = 48
  special = false
}

locals {
  ssh_keys = [for k in split("\n", trimspace(file(pathexpand(var.ssh_public_key_file)))) : k if trimspace(k) != ""]

  # Every node is a k3s server (control plane + etcd + worker).
  all_nodes = {
    pmx = { hostname = "k3s-pmx", provider = "proxmox", open_host_firewall = false, enabled = true }
    aws = { hostname = "k3s-aws", provider = "aws", open_host_firewall = false, enabled = true }
    oci = { hostname = "k3s-oci", provider = "oci", open_host_firewall = true, enabled = var.enable_oci }
    gcp = { hostname = "k3s-gcp", provider = "gcp", open_host_firewall = false, enabled = var.enable_gcp }
  }
  nodes = { for k, n in local.all_nodes : k => n if n.enabled }

  init_hostname = local.nodes[var.init_node].hostname

  user_data = {
    for key, node in local.nodes : key => "#cloud-config\n${yamlencode({
      hostname          = node.hostname
      preserve_hostname = false
      users = [{
        name                = "toor"
        groups              = ["sudo"]
        shell               = "/bin/bash"
        sudo                = "ALL=(ALL) NOPASSWD:ALL"
        lock_passwd         = true
        ssh_authorized_keys = local.ssh_keys
      }]
      write_files = [
        {
          path        = "/usr/local/sbin/k3s-bootstrap.sh"
          permissions = "0700"
          content = templatefile("${path.module}/templates/bootstrap.sh.tftpl", {
            hostname           = node.hostname
            provider           = node.provider
            is_init            = key == var.init_node
            init_hostname      = local.init_hostname
            open_host_firewall = node.open_host_firewall
            tailscale_auth_key = var.tailscale_auth_key
            tailscale_args = join(" ", concat(
              length(var.tailscale_tags) > 0 ? ["--advertise-tags=${join(",", var.tailscale_tags)}"] : [],
              var.tailscale_ssh ? ["--ssh"] : [],
            ))
            k3s_token   = random_password.k3s_token.result
            k3s_channel = var.k3s_channel
            k3s_version = var.k3s_version
            k3s_disable = var.k3s_disable
          })
        },
        {
          # Flannel runs on tailscale0; if tailscaled restarts, the VXLAN device is lost, so restart k3s with it.
          path    = "/etc/systemd/system/k3s.service.d/10-tailscale.conf"
          content = "[Unit]\nAfter=tailscaled.service\nWants=tailscaled.service\nPartOf=tailscaled.service\n"
        },
      ]
      runcmd = [["/usr/local/sbin/k3s-bootstrap.sh"]]
    })}"
  }
}
