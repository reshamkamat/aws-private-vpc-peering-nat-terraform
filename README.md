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
