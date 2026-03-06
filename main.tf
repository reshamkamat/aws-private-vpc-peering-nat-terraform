# =========================
# main.tf (Region: us-east-1)
# Adds: Internet access for both private instances via NAT (no public IP on EC2)
# =========================

# 1) Pick an available AZ automatically
data "aws_availability_zones" "az" {
  state = "available"
}

# 2) Current region (so you don't hardcode endpoints)
data "aws_region" "current" {}

# 3) Amazon Linux 2 AMI (reliable)
data "aws_ami" "al2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# 4) IAM Assume Role policy for EC2 (SSM)
data "aws_iam_policy_document" "assume_ec2" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# ---------------- VPC A ----------------
resource "aws_vpc" "a" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "vpc-a" }
}

# Private subnet (EC2-A here)
resource "aws_subnet" "a_private" {
  vpc_id                  = aws_vpc.a.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = data.aws_availability_zones.az.names[0]
  map_public_ip_on_launch = false
  tags                    = { Name = "a-private" }
}

# Public subnet (NAT-A here)
resource "aws_subnet" "a_public" {
  vpc_id                  = aws_vpc.a.id
  cidr_block              = "10.10.10.0/24"
  availability_zone       = data.aws_availability_zones.az.names[0]
  map_public_ip_on_launch = true
  tags                    = { Name = "a-public" }
}

# IGW for VPC-A
resource "aws_internet_gateway" "a_igw" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "a-igw" }
}

# Public route table for VPC-A (public subnet -> IGW)
resource "aws_route_table" "a_public_rt" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "a-public-rt" }
}

resource "aws_route" "a_public_internet" {
  route_table_id         = aws_route_table.a_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.a_igw.id
}

resource "aws_route_table_association" "a_public_assoc" {
  subnet_id      = aws_subnet.a_public.id
  route_table_id = aws_route_table.a_public_rt.id
}

# Private route table for VPC-A (private subnet)
resource "aws_route_table" "a_rt" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "a-private-rt" }
}

resource "aws_route_table_association" "a_assoc" {
  subnet_id      = aws_subnet.a_private.id
  route_table_id = aws_route_table.a_rt.id
}

# NAT Gateway for VPC-A (needs EIP + public subnet)
resource "aws_eip" "a_nat_eip" {
  domain = "vpc"
  tags   = { Name = "a-nat-eip" }
}

resource "aws_nat_gateway" "a_nat" {
  allocation_id = aws_eip.a_nat_eip.id
  subnet_id     = aws_subnet.a_public.id
  depends_on    = [aws_internet_gateway.a_igw]
  tags          = { Name = "a-nat" }
}

# Default route for private subnet A -> NAT (gives internet WITHOUT public IP)
resource "aws_route" "a_private_internet" {
  route_table_id         = aws_route_table.a_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.a_nat.id
}

# ---------------- VPC B ----------------
resource "aws_vpc" "b" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "vpc-b" }
}

# Private subnet (EC2-B here)
resource "aws_subnet" "b_private" {
  vpc_id                  = aws_vpc.b.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = data.aws_availability_zones.az.names[0]
  map_public_ip_on_launch = false
  tags                    = { Name = "b-private" }
}

# Public subnet (NAT-B here)
resource "aws_subnet" "b_public" {
  vpc_id                  = aws_vpc.b.id
  cidr_block              = "10.20.10.0/24"
  availability_zone       = data.aws_availability_zones.az.names[0]
  map_public_ip_on_launch = true
  tags                    = { Name = "b-public" }
}

# IGW for VPC-B
resource "aws_internet_gateway" "b_igw" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "b-igw" }
}

# Public route table for VPC-B (public subnet -> IGW)
resource "aws_route_table" "b_public_rt" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "b-public-rt" }
}

resource "aws_route" "b_public_internet" {
  route_table_id         = aws_route_table.b_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.b_igw.id
}

resource "aws_route_table_association" "b_public_assoc" {
  subnet_id      = aws_subnet.b_public.id
  route_table_id = aws_route_table.b_public_rt.id
}

# Private route table for VPC-B (private subnet)
resource "aws_route_table" "b_rt" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "b-private-rt" }
}

resource "aws_route_table_association" "b_assoc" {
  subnet_id      = aws_subnet.b_private.id
  route_table_id = aws_route_table.b_rt.id
}

# NAT Gateway for VPC-B
resource "aws_eip" "b_nat_eip" {
  domain = "vpc"
  tags   = { Name = "b-nat-eip" }
}

resource "aws_nat_gateway" "b_nat" {
  allocation_id = aws_eip.b_nat_eip.id
  subnet_id     = aws_subnet.b_public.id
  depends_on    = [aws_internet_gateway.b_igw]
  tags          = { Name = "b-nat" }
}

# Default route for private subnet B -> NAT
resource "aws_route" "b_private_internet" {
  route_table_id         = aws_route_table.b_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.b_nat.id
}

# ---------------- Peering ----------------
resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = aws_vpc.a.id
  peer_vpc_id = aws_vpc.b.id
  auto_accept = true
  tags        = { Name = "a-to-b" }
}

# Routes via peering (both sides) - keep this for private-to-private connectivity
resource "aws_route" "a_to_b" {
  route_table_id            = aws_route_table.a_rt.id
  destination_cidr_block    = aws_vpc.b.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

resource "aws_route" "b_to_a" {
  route_table_id            = aws_route_table.b_rt.id
  destination_cidr_block    = aws_vpc.a.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

# ---------------- Security Groups (STRICT ping only) ----------------
resource "aws_security_group" "a_sg" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "a-sg" }

  ingress {
    protocol    = "icmp"
    from_port   = -1
    to_port     = -1
    cidr_blocks = ["10.20.1.10/32"] # ONLY EC2-B
  }

  # allow outbound (needed for internet + SSM + DNS + yum)
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "b_sg" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "b-sg" }

  ingress {
    protocol    = "icmp"
    from_port   = -1
    to_port     = -1
    cidr_blocks = ["10.10.1.10/32"] # ONLY EC2-A
  }

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------------- IAM for SSM ----------------
resource "aws_iam_role" "ssm_role" {
  name               = "two-vpcs-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.assume_ec2.json
}

resource "aws_iam_role_policy_attachment" "ssm_attach" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_profile" {
  name = "two-vpcs-ssm-profile"
  role = aws_iam_role.ssm_role.name
}

# ---------------- OPTIONAL: VPC Endpoints for SSM (still OK even with NAT) ----------------
locals {
  ssm_services = ["ssm", "ssmmessages", "ec2messages"]
}

resource "aws_security_group" "a_ep_sg" {
  vpc_id = aws_vpc.a.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.a_private.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "b_ep_sg" {
  vpc_id = aws_vpc.b.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.b_private.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc_endpoint" "a_ssm" {
  for_each            = toset(local.ssm_services)
  vpc_id              = aws_vpc.a.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [aws_subnet.a_private.id]
  security_group_ids  = [aws_security_group.a_ep_sg.id]
}

resource "aws_vpc_endpoint" "b_ssm" {
  for_each            = toset(local.ssm_services)
  vpc_id              = aws_vpc.b.id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [aws_subnet.b_private.id]
  security_group_ids  = [aws_security_group.b_ep_sg.id]
}

# ---------------- EC2 Instances (NO public IP) ----------------
resource "aws_instance" "a" {
  ami                         = data.aws_ami.al2.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.a_private.id
  vpc_security_group_ids      = [aws_security_group.a_sg.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ssm_profile.name
  private_ip                  = "10.10.1.10"
  tags                        = { Name = "ec2-a" }
}

resource "aws_instance" "b" {
  ami                         = data.aws_ami.al2.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.b_private.id
  vpc_security_group_ids      = [aws_security_group.b_sg.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ssm_profile.name
  private_ip                  = "10.20.1.10"
  tags                        = { Name = "ec2-b" }
}

# ---------------- Outputs ----------------
output "ec2_a_private_ip" { value = aws_instance.a.private_ip }
output "ec2_b_private_ip" { value = aws_instance.b.private_ip }
output "ec2_a_id" { value = aws_instance.a.id }
output "ec2_b_id" { value = aws_instance.b.id }
output "nat_a_id" { value = aws_nat_gateway.a_nat.id }
output "nat_b_id" { value = aws_nat_gateway.b_nat.id }
