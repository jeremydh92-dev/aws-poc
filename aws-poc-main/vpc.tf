# VPC Module using terraform-aws-modules/vpc/aws
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.17.0"

  name = "${var.project_name}-vpc"
  cidr = var.vpc_cidr

  azs             = var.availability_zones
  public_subnets  = var.management_subnet_cidrs   # Management subnets (accessible from internet)
  private_subnets = var.application_subnet_cidrs  # Application subnets (not accessible from internet)
  database_subnets = var.backend_subnet_cidrs     # Backend subnets (not accessible from internet)

  enable_nat_gateway = true
  single_nat_gateway = true
  enable_dns_hostnames = true
  enable_dns_support = true

  # Tags
  public_subnet_tags = {
    Type = "Management"
    Name = "Management-Subnet"
  }

  private_subnet_tags = {
    Type = "Application"
    Name = "Application-Subnet"
  }

  database_subnet_tags = {
    Type = "Backend"
    Name = "Backend-Subnet"
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment
    Project     = var.project_name
  }
}
