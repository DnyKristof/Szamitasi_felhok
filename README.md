# Multi-cloud k3s over Tailscale

One Terraform stack that creates one VM on each platform. Every VM is a k3s **server**: control plane, embedded etcd and worker all on one node.

| Key | Platform | Hostname | Default size |
|---|---|---|---|
| `pmx` | Proxmox (`proxmox` node, VM 320, `192.168.1.209`) | `k3s-pmx` | 4 vCPU / 8 GB / 64 GB, amd64 |
| `aws` | AWS Academy Learner Lab (`us-east-1`) | `k3s-aws` | t3.medium (2 vCPU / 4 GB), amd64 |
| `oci` | Oracle Cloud Always Free | `k3s-oci` | VM.Standard.A1.Flex 2 OCPU / 12 GB, **arm64** |
| `gcp` | Google Cloud (`europe-west3-a`) | `k3s-gcp` | e2-medium (2 vCPU / 4 GB), amd64 |

Terraform only creates the infrastructure. Everything after that happens in cloud-init ([templates/bootstrap.sh.tftpl](templates/bootstrap.sh.tftpl)), which:

1. Grows the root filesystem. The Proxmox template keeps root on LVM, which cloud-init's growpart does not extend.
2. Turns off swap. On OCI it also removes Oracle's default iptables `REJECT` rules, because the OCI security list does the firewalling.
3. Installs Tailscale and joins the tailnet as `k3s-<platform>` with the auth key.
4. Installs a k3s server with `node-ip`/`advertise-address` set to the node's Tailscale IP and `flannel-iface: tailscale0`. All etcd, API and pod (VXLAN) traffic therefore goes over the tailnet.
   - The `init_node` (default `pmx`) starts the cluster with `cluster-init: true`.
   - The other nodes look up the init node's tailnet IP with `tailscale ip -4 k3s-pmx`, wait up to an hour for its API, and then join as servers.

The only ports open to the internet on AWS and OCI are SSH from `admin_cidr` and UDP 41641, so Tailscale can make direct connections instead of going through DERP relays.

## Prerequisites

### Tailscale auth key
In the Tailscale admin console, go to **Settings → Keys → Generate auth key** and choose:
- **Reusable**: all 3 (later 4) nodes use the same key.
- **Pre-approved**: only needed if device approval is turned on.
- Not ephemeral. These are servers, and their tailnet IPs must stay the same after a reboot.
- Optional **tags**, e.g. `tag:k3s`. If you use tags, set `tailscale_tags = ["tag:k3s"]`. Your ACL must also allow `tag:k3s` → `tag:k3s:*` (etcd 2379-2380, API 6443, kubelet 10250, VXLAN UDP 8472).

> If a device with the same name (`k3s-pmx`, …) already exists in the tailnet, the new device is renamed to `k3s-pmx-1`. The joining nodes would then look up the wrong device. Delete old devices before rebuilding.

### Proxmox
This uses the same template (`9999`) and credentials as `terraform-proxmox`. Custom cloud-init user data is stored as a snippet on `wdred1`, which has the `snippets` content type. The provider uploads the snippet **over SSH** as `root` using `~/.ssh/id_rsa`.

### AWS Learner Lab
Start the lab, then copy the AWS CLI credentials from **AWS Details** into `~/.aws/credentials` (`[default]`). They expire when the lab session ends. When the lab stops, the instance stops too. With 3 etcd members the cluster keeps quorum, and the node rejoins automatically when the lab starts again, because Tailscale and k3s state are on disk.

### Oracle Cloud (step by step)
1. **Sign up** at <https://signup.cloud.oracle.com>. A credit card is required for verification, but you are not charged on the Free Tier. The **home region** you choose is permanent, and Always Free compute only runs there. Pick a region close to you, e.g. `eu-frankfurt-1`.
2. *(Recommended)* **Upgrade to Pay As You Go** (Billing → Upgrade). Always Free resources stay free. Free-only accounts often get `Out of host capacity` for A1 instances, and PAYG accounts get capacity much more easily. You can set a budget alert of $1 for peace of mind.
3. **Create an API key:** click the profile icon (top right) → *My profile* → *API keys* → **Add API key** → *Generate API key pair*.
   - Download the private key and save it as `~/.oci/oci_api_key.pem` (`chmod 600`).
   - Click **Add**. The console shows a *Configuration file preview*. Paste it into `~/.oci/config` and change `key_file=` to `~/.oci/oci_api_key.pem`:
     ```ini
     [DEFAULT]
     user=ocid1.user.oc1..xxxx
     fingerprint=aa:bb:...
     tenancy=ocid1.tenancy.oc1..xxxx
     region=eu-frankfurt-1
     key_file=~/.oci/oci_api_key.pem
     ```
   - `chmod 600 ~/.oci/config`
4. Put `tenancy` and `region` from that file into `terraform.tfvars` as `oci_tenancy_ocid` and `oci_region`.

**Why A1.Flex 2 OCPU / 12 GB?** Always Free includes 4 OCPUs and 24 GB of A1 (ARM) capacity, plus 200 GB of block storage in total. Using half leaves room for another free VM. The other free shape, `VM.Standard.E2.1.Micro`, has 1 GB RAM, which is too little for a k3s server running etcd. A1 is arm64, so the workloads you run must have multi-arch images. You can also schedule by architecture with `kubernetes.io/arch`.

If you get **`Out of host capacity`**, set `oci_availability_domain_index` to 1 or 2 if your region has more than one AD, try again later, or upgrade to PAYG.

### Google Cloud
The Always Free `e2-micro` has 1 GB RAM, which is too little for a k3s server, so the default is `e2-medium`, paid from the $300 trial credit.
```bash
gcloud auth login
gcloud auth application-default login     # credentials for Terraform
gcloud projects create k3s-multicloud-$RANDOM
gcloud billing projects link <project-id> --billing-account=<id from: gcloud billing accounts list>
gcloud services enable compute.googleapis.com --project=<project-id>
```
Set `gcp_project_id` in `terraform.tfvars`.

### Turning platforms off
`enable_oci = false` / `enable_gcp = false` skips that node and its network. Keep at least 3 nodes for etcd to tolerate one failure.

## Configure & apply

```bash
cp terraform.tfvars.example terraform.tfvars              # admin_cidr, oci_region, oci_tenancy_ocid
cp secrets.auto.tfvars.example secrets.auto.tfvars        # tailscale key, proxmox creds
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

All three VMs boot in parallel. The AWS and OCI nodes wait until `k3s-pmx` serves the API and then join it. The whole process takes about 5–10 minutes.

## Use the cluster
Your workstation must be on the tailnet.

```bash
$(terraform output -raw kubeconfig_command)   # or copy it from `terraform output kubeconfig_command`
export KUBECONFIG=~/.kube/config-multicloud
kubectl get nodes -o wide       # 3 nodes, INTERNAL-IP = 100.x tailnet IPs
```

## Debugging
On a node (`ssh toor@k3s-aws` over Tailscale, or SSH to its public IP from `admin_cidr`):
```bash
sudo cat /var/log/k3s-bootstrap.log         # this stack's bootstrap script
sudo cloud-init status --long
sudo journalctl -u k3s -f
tailscale status; tailscale ping k3s-pmx    # "via DERP" means a relayed, slow path; check UDP 41641
```

## Notes
- **etcd quorum:** with 3 servers, any 1 can be down. With 4 servers, quorum is 3, so it still tolerates only 1 down.
- **Secrets in user data:** the Tailscale key and the k3s token are in the cloud-init user data on every platform (Proxmox snippet, EC2 user data, OCI/GCE metadata) and in the Terraform state. Use an expiring auth key.
- **Changing cloud-init** only takes effect on first boot. To re-bootstrap a node, replace it, e.g. `terraform apply -replace=aws_instance.aws`. Before that, remove the old node from the cluster (`kubectl delete node k3s-aws`) and from the tailnet.
