data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# Not every us-east-1 AZ offers every instance type (e.g. us-east-1e).
data "aws_ec2_instance_type_offerings" "aws" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = [var.aws_instance_type]
  }
}

resource "aws_vpc" "k3s" {
  cidr_block           = var.aws_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = var.cluster_name }
}

resource "aws_internet_gateway" "k3s" {
  vpc_id = aws_vpc.k3s.id
  tags   = { Name = var.cluster_name }
}

resource "aws_subnet" "k3s" {
  vpc_id                  = aws_vpc.k3s.id
  cidr_block              = cidrsubnet(var.aws_vpc_cidr, 8, 0)
  availability_zone       = sort(data.aws_ec2_instance_type_offerings.aws.locations)[0]
  map_public_ip_on_launch = true
  tags                    = { Name = var.cluster_name }
}

resource "aws_route_table" "k3s" {
  vpc_id = aws_vpc.k3s.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.k3s.id
  }

  tags = { Name = var.cluster_name }
}

resource "aws_route_table_association" "k3s" {
  subnet_id      = aws_subnet.k3s.id
  route_table_id = aws_route_table.k3s.id
}

resource "aws_security_group" "k3s" {
  name_prefix = "${var.cluster_name}-"
  description = "k3s node: cluster traffic goes over Tailscale, only SSH and Tailscale are open"
  vpc_id      = aws_vpc.k3s.id
  tags        = { Name = var.cluster_name }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.k3s.id
  cidr_ipv4         = var.admin_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  description       = "SSH from admin"
}

resource "aws_vpc_security_group_ingress_rule" "tailscale" {
  security_group_id = aws_security_group.k3s.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "udp"
  from_port         = 41641
  to_port           = 41641
  description       = "Tailscale direct connections (avoids DERP relays)"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.k3s.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

locals {
  aws_benchmark_sources = concat([var.admin_cidr], [for ip in google_compute_instance.gcp[*].network_interface[0].access_config[0].nat_ip : "${ip}/32"])
}

resource "aws_vpc_security_group_ingress_rule" "benchmark_icmp" {
  count             = var.benchmark_access ? (var.enable_gcp ? 2 : 1) : 0
  security_group_id = aws_security_group.k3s.id
  cidr_ipv4         = local.aws_benchmark_sources[count.index]
  ip_protocol       = "icmp"
  from_port         = 8
  to_port           = -1
  description       = "Benchmark: ping"
}

resource "aws_vpc_security_group_ingress_rule" "benchmark_iperf" {
  count             = var.benchmark_access ? (var.enable_gcp ? 2 : 1) : 0
  security_group_id = aws_security_group.k3s.id
  cidr_ipv4         = local.aws_benchmark_sources[count.index]
  ip_protocol       = "tcp"
  from_port         = 5201
  to_port           = 5201
  description       = "Benchmark: iperf3"
}

resource "aws_instance" "aws" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.aws_instance_type
  subnet_id              = aws_subnet.k3s.id
  vpc_security_group_ids = [aws_security_group.k3s.id]
  user_data              = local.user_data["aws"]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = var.aws_disk_size_gb
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = local.nodes.aws.hostname, Role = "k3s-server" }

  lifecycle {
    ignore_changes = [ami]
  }
}
