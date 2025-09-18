# AWS Terraform POC Environment

A proof-of-concept AWS environment built with Terraform modules, featuring proper network segmentation, security controls, and auto-scaling capabilities.

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        Internet Gateway                         │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                    Management Subnets                           │
│              (10.1.1.0/24, 10.1.2.0/24)                       │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Management EC2 Instance                    │   │
│  │              (t2.micro, Public IP)                      │   │
│  │              - AWS CLI, Terraform                       │   │
│  │              - SSH access to ASG instances              │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                Application Load Balancer                       │
│              (HTTP/HTTPS from Internet)                        │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                  Application Subnets                           │
│             (10.1.10.0/24, 10.1.11.0/24)                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Auto Scaling Group                         │   │
│  │              (2-6 t2.micro instances)                   │   │
│  │              - Apache web server                        │   │
│  │              - Health checks enabled                    │   │
│  │              - Auto-scaling based on demand             │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────┬───────────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────────┐
│                    Backend Subnets                             │
│             (10.1.20.0/24, 10.1.21.0/24)                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Reserved for Future Use                    │   │
│  │              (Database, Cache, etc.)                    │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Features

### Network Architecture
- **VPC**: `10.1.0.0/16` CIDR block
- **3 Subnet Types** across 2 Availability Zones:
  - **Management**: Public subnets (10.1.1.0/24, 10.1.2.0/24)
  - **Application**: Private subnets (10.1.10.0/24, 10.1.11.0/24)
  - **Backend**: Private subnets (10.1.20.0/24, 10.1.21.0/24)
- **Internet Gateway**: For Management subnet internet access
- **NAT Gateway**: For private subnet outbound internet access

### Security Controls
- **ALB Security Group**: Allows HTTP/HTTPS from internet
- **ASG Security Group**: Allows SSH from Management, HTTP from ALB
- **Management Security Group**: Allows SSH from specific IP only
- **Network Segmentation**: Proper isolation between tiers

### Compute Resources
- **Application Load Balancer**: Distributes traffic to ASG instances
- **Auto Scaling Group**: 2-6 t2.micro instances with Apache
- **Management Instance**: t2.micro with management tools
- **Health Checks**: ELB health checks for ASG instances

## File Structure

```
iac-cf/
├── backend.tf                 # Terraform state backend (S3 + DynamoDB)
├── provider.tf               # AWS provider configuration
├── variables.tf              # Global variables
├── outputs.tf                # All module outputs
├── versions.tf               # Terraform and provider versions
├── vpc.tf                    # VPC module configuration
├── security-groups.tf        # Security groups module
├── alb.tf                    # Application Load Balancer module
├── asg.tf                    # Auto Scaling Group module
├── management-instance.tf    # Management EC2 instance module
├── user_data.sh              # Apache installation script
├── iam.tf                    # IAM service-linked roles
└── README.md                 # This documentation
```

## 🛠️ Prerequisites

- **Terraform**: v1.3.0 or higher
- **AWS CLI**: Configured with appropriate credentials
- **S3 Bucket**: `terraform-coalf` for state storage
- **DynamoDB Table**: `terraform-locks` for state locking

## Deployment

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply
   ```

4. **View outputs**:
   ```bash
   terraform output
   ```

## 🔧 Configuration

### Key Variables (variables.tf)
- `aws_region`: AWS region (default: us-east-1)
- `environment`: Environment name (default: poc)
- `project_name`: Project name (default: aws-terraform-poc)
- `allowed_ssh_cidr`: CIDR allowed to SSH to management instance
- `asg_min_size`: Minimum ASG instances (default: 2)
- `asg_max_size`: Maximum ASG instances (default: 6)
- `instance_type`: EC2 instance type (default: t2.micro)

### Important Outputs
- `alb_dns_name`: ALB DNS name for web access
- `management_instance_public_ip`: Management instance public IP
- `management_private_key_path`: Path to SSH private key
- `vpc_id`: VPC ID for reference

## Accessing the Environment

### Web Access
- **URL**: Use the ALB DNS name from outputs
- **Port**: 80 (HTTP)
- **Health Check**: `/` endpoint

### Management Access
1. **SSH to Management Instance**:
   ```bash
   ssh -i management-key.pem ec2-user@<management_public_ip>
   ```

2. **SSH to ASG Instances** (from Management instance):
   ```bash
   ssh -i management-key.pem ec2-user@<asg_private_ip>
   ```

3. **Use Management Scripts**:
   ```bash
   ./manage-asg.sh  # List ASG instances and ALB health
   ```

## Monitoring & Management

### Management Tools Installed
- **AWS CLI v2**: For AWS resource management
- **Terraform 1.3.0**: For infrastructure management
- **htop, tree, wget, curl, git, unzip**: Utility tools

### Management Scripts
- `manage-asg.sh`: Lists ASG instances, ALB health, and DNS name
- SSH config: Pre-configured for easy ASG access

## 🧹 Cleanup

To destroy the entire environment:
```bash
terraform destroy
```

**Note**: Ensure the ALB deletion protection is disabled if you encounter issues.

## Technical Requirements Met

**Network**: 1 VPC (10.1.0.0/16) with 3 subnets across 2 AZs  
**Subnets**: Application, Management, Backend (all /24)  
**Management**: Accessible from internet  
**Private Subnets**: Not accessible from internet  
**Compute**: EC2 in ASG (2-6 instances, t2.micro)  
**Security**: Proper security groups with least privilege  
**Apache**: Scripted installation on ASG instances  
**ALB**: Load balancer for web traffic  
**Management Instance**: SSH access to ASG instances  

## Best Practices Implemented

- **Infrastructure as Code**: All resources defined in Terraform
- **Modular Design**: Using official terraform-aws-modules
- **Security**: Network segmentation and least privilege access
- **Scalability**: Auto Scaling Group with health checks
- **Monitoring**: Health checks and management tools
- **Documentation**: Comprehensive README and inline comments

## Module Sources

- **VPC**: `terraform-aws-modules/vpc/aws` v5.17.0
- **Security Groups**: `terraform-aws-modules/security-group/aws` v5.1.2
- **ALB**: `terraform-aws-modules/alb/aws` v9.1.0
- **ASG**: `terraform-aws-modules/autoscaling/aws` v7.3.1
- **EC2**: `terraform-aws-modules/ec2-instance/aws` v5.6.1

## Additional Documentation

- **[SRE Analysis](SRE-ANALYSIS.md)** - Comprehensive infrastructure analysis including security gaps, availability issues, and cost optimization opportunities
- **[Improvement Plan](IMPROVEMENT-PLAN.md)** - Prioritized roadmap for enhancing security, resilience, cost, and maintainability
- **[Operational Runbook](OPERATIONAL-RUNBOOK.md)** - Complete deployment, maintenance, and incident response procedures

---

**Created using Terraform modules and AWS best practices**
