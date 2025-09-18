# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (Management)"
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "IDs of the private subnets (Application)"
  value       = module.vpc.private_subnets
}

output "database_subnet_ids" {
  description = "IDs of the database subnets (Backend)"
  value       = module.vpc.database_subnets
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.vpc.igw_id
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = module.vpc.natgw_ids[0]
}

# Security Group Outputs
output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = module.alb_sg.security_group_id
}

output "asg_security_group_id" {
  description = "ID of the ASG security group"
  value       = module.asg_sg.security_group_id
}

output "management_security_group_id" {
  description = "ID of the management security group"
  value       = module.management_sg.security_group_id
}

# Application Load Balancer Outputs
output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.alb.zone_id
}

output "alb_target_group_arn" {
  description = "ARN of the ALB target group"
  value       = aws_lb_target_group.app.arn
}

# Auto Scaling Group Outputs
output "asg_id" {
  description = "ID of the Auto Scaling Group"
  value       = module.asg.autoscaling_group_id
}

output "asg_arn" {
  description = "ARN of the Auto Scaling Group"
  value       = module.asg.autoscaling_group_arn
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.asg.autoscaling_group_name
}

# Management Instance Outputs
output "management_instance_id" {
  description = "ID of the management instance"
  value       = module.management_instance.id
}

output "management_instance_public_ip" {
  description = "Public IP of the management instance"
  value       = module.management_instance.public_ip
}

output "management_instance_private_ip" {
  description = "Private IP of the management instance"
  value       = module.management_instance.private_ip
}

output "management_instance_public_dns" {
  description = "Public DNS of the management instance"
  value       = module.management_instance.public_dns
}

output "management_private_key_path" {
  description = "Path to the management instance private key"
  value       = local_file.management_private_key.filename
}

# Monitoring Outputs
output "sns_topic_arn" {
  description = "ARN of the SNS topic for alerts"
  value       = module.sns_topic.topic_arn
}

output "cloudwatch_dashboard_url" {
  description = "URL of the CloudWatch dashboard"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}
