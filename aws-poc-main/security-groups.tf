# Security Groups using terraform-aws-modules/security-group/aws

# ALB Security Group - Allow HTTP/HTTPS from internet
module "alb_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.2"

  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = module.vpc.vpc_id

  # Inbound rules
  ingress_with_cidr_blocks = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      description = "HTTP from internet"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      description = "HTTPS from internet"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  # Outbound rules - Allow all outbound traffic
  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      description = "All outbound traffic"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  tags = {
    Name        = "${var.project_name}-alb-sg"
    Environment = var.environment
    Type        = "ALB"
  }
}

# ASG Security Group - Allow SSH from Management, HTTP from ALB
module "asg_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.2"

  name        = "${var.project_name}-asg-sg"
  description = "Security group for Auto Scaling Group instances"
  vpc_id      = module.vpc.vpc_id

  # Inbound rules
  ingress_with_source_security_group_id = [
    {
      from_port                = 22
      to_port                  = 22
      protocol                 = "tcp"
      description              = "SSH from Management instance"
      source_security_group_id = module.management_sg.security_group_id
    },
    {
      from_port                = 80
      to_port                  = 80
      protocol                 = "tcp"
      description              = "HTTP from ALB"
      source_security_group_id = module.alb_sg.security_group_id
    }
  ]

  # Outbound rules - Restricted to specific ports only (Security Hardening)
  egress_with_cidr_blocks = [
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      description = "HTTPS outbound for package updates and AWS APIs"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      description = "HTTP outbound for package updates"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      from_port   = 53
      to_port     = 53
      protocol    = "udp"
      description = "DNS resolution"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      from_port   = 123
      to_port     = 123
      protocol    = "udp"
      description = "NTP time synchronization"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  tags = {
    Name        = "${var.project_name}-asg-sg"
    Environment = var.environment
    Type        = "ASG"
  }
}

# Management Security Group - Allow SSH from specific IP only
module "management_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.2"

  name        = "${var.project_name}-management-sg"
  description = "Security group for Management instance"
  vpc_id      = module.vpc.vpc_id

  # Inbound rules
  ingress_with_cidr_blocks = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      description = "SSH from specific IP"
      cidr_blocks = var.allowed_ssh_cidr
    }
  ]

  # Outbound rules - Allow all outbound traffic
  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      description = "All outbound traffic"
      cidr_blocks = "0.0.0.0/0"
    }
  ]

  tags = {
    Name        = "${var.project_name}-management-sg"
    Environment = var.environment
    Type        = "Management"
  }
}
