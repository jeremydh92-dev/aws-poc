# Global Variables
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "poc"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "aws-terraform-poc"
}

# VPC Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# Subnet Variables
variable "management_subnet_cidrs" {
  description = "CIDR blocks for management subnets (public)"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "application_subnet_cidrs" {
  description = "CIDR blocks for application subnets (private)"
  type        = list(string)
  default     = ["10.1.10.0/24", "10.1.11.0/24"]
}

variable "backend_subnet_cidrs" {
  description = "CIDR blocks for backend subnets (private)"
  type        = list(string)
  default     = ["10.1.20.0/24", "10.1.21.0/24"]
}

# Security Group Variables
variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH to management instance"
  type        = string
  default     = "110.93.227.174/32"  # Specific IP allowed to SSH
}

# Auto Scaling Group Variables
variable "asg_min_size" {
  description = "Minimum number of instances in ASG"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of instances in ASG"
  type        = number
  default     = 6
}

variable "asg_desired_capacity" {
  description = "Desired number of instances in ASG"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

# Application Load Balancer Variables
variable "alb_name" {
  description = "Name of the Application Load Balancer"
  type        = string
  default     = "poc-alb"
}
