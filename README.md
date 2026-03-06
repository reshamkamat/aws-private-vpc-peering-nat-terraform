# AWS Private VPC Peering with NAT Gateway (Terraform)

This project demonstrates a secure AWS networking architecture built using Terraform.

## Architecture

- Two VPCs with non-overlapping CIDR blocks
- Private EC2 instances without public IP
- VPC Peering for internal communication
- NAT Gateway for outbound internet access
- Internet access blocked for inbound traffic
- Secure access using AWS Systems Manager Session Manager

## Services Used

- AWS VPC
- EC2
- VPC Peering
- Route Tables
- Security Groups
- Internet Gateway
- NAT Gateway
- IAM
- AWS Systems Manager
- Terraform

# AWS Private VPC Peering with NAT Gateway using Terraform

This project demonstrates a **secure AWS networking architecture** built using **Terraform**.  
It creates two isolated VPCs with private EC2 instances that communicate using **VPC Peering**, while outbound internet access is provided via **NAT Gateway**.

---

## Architecture Diagram


                Internet
                   |
           +----------------+
           | Internet GW A  |
           +----------------+
                   |
           +----------------+
           | NAT Gateway A  |
           +----------------+
                   |
  +-----------------------------------+
  | VPC-A (10.10.0.0/16)              |
  | Private Subnet 10.10.1.0/24       |
  | EC2-A (10.10.1.10)                |
  +-----------------------------------+
                   |
              VPC Peering
                   |
  +-----------------------------------+
  | VPC-B (10.20.0.0/16)              |
  | Private Subnet 10.20.1.0/24       |
  | EC2-B (10.20.1.10)                |
  +-----------------------------------+
                   |
           +----------------+
           | NAT Gateway B  |
           +----------------+
                   |
           +----------------+
           | Internet GW B  |
           +----------------+
                   |
                Internet


---

# Project Features

- Two isolated AWS VPC networks
- Private EC2 instances with **no public IP**
- Secure **VPC Peering** communication
- Strict security group rules allowing **ICMP only between instances**
- **Outbound internet access via NAT Gateway**
- **No inbound internet access**
- Secure instance access using **AWS Systems Manager Session Manager**
- Infrastructure created using **Terraform**

---

# AWS Services Used

- VPC
- EC2
- VPC Peering
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups
- IAM
- AWS Systems Manager
- Terraform

---

# Network Design

### VPC A
CIDR: `10.10.0.0/16`

Private Subnet: `10.10.1.0/24`

EC2-A: `10.10.1.10`

---

### VPC B
CIDR: `10.20.0.0/16`

Private Subnet: `10.20.1.0/24`

EC2-B: `10.20.1.10`

---

# Traffic Flow

### Private communication


### EC2-A → Route Table → VPC Peering → Route Table → EC2-B

### Outbound Internet


### EC2 → NAT Gateway → Internet Gateway → Internet

### Inbound internet
Blocked because:
- EC2 instances have **no public IP**
- Instances are in **private subnets**
- NAT Gateway does **not allow inbound traffic**

---

# Terraform Files

| File | Description |
|-----|-------------|
| main.tf | Infrastructure resources |
| versions.tf | Terraform provider configuration |
| .gitignore | Ignores Terraform state files |

---

# How to Deploy

```bash
terraform init
terraform plan
terraform apply

## Validation Tests

The following tests were performed to validate the infrastructure.

### 1. Instance Access
- Connected to EC2 instances using AWS Systems Manager Session Manager.
- No SSH or public IP was used.

### 2. Cross VPC Connectivity
- Verified communication between EC2-A and EC2-B using ping.

Example:

ping 10.20.1.10
ping 10.10.1.10

### 3. Outbound Internet Access
- Verified internet access from private EC2 instances through NAT Gateway.

Example:

curl https://example.com

### 4. Security Validation
- Confirmed that instances do not have public IP addresses.
- Verified that inbound internet traffic is blocked.

How to Run 

## How to Run This Project

### Prerequisites

- AWS account
- AWS CLI installed
- Terraform installed
- AWS credentials configured

### Clone repository

git clone https://github.com/reshamkamat/aws-private-vpc-peering-nat-terraform.git

cd aws-private-vpc-peering-nat-terraform

### Initialize Terraform

terraform init

### Check execution plan

terraform plan

### Deploy infrastructure

terraform apply

Type **yes** when prompted.

### Destroy infrastructure after testing

terraform Destroy










