output "public_ips" {
  value = {
    pmx = split("/", var.proxmox_vm.ip)[0]
    aws = aws_instance.aws.public_ip
    oci = one(oci_core_instance.oci[*].public_ip)
    gcp = one(google_compute_instance.gcp[*].network_interface[0].access_config[0].nat_ip)
  }
}

output "tailscale_hostnames" {
  value = { for k, n in local.nodes : k => n.hostname }
}

output "kubeconfig_command" {
  description = "Fetch the kubeconfig over Tailscale once the init node is up"
  value       = "ssh toor@${local.init_hostname} sudo cat /etc/rancher/k3s/k3s.yaml | sed 's/127.0.0.1/${local.init_hostname}/' > ~/.kube/config-multicloud"
}

output "k3s_token" {
  value     = random_password.k3s_token.result
  sensitive = true
}
