# Auto Scaling Group using terraform-aws-modules/autoscaling/aws
module "asg" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "7.3.1"

  name = "${var.project_name}-asg"


  # Launch template
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  # Security groups
  security_groups = [module.asg_sg.security_group_id]

  # VPC and subnets
  vpc_zone_identifier = module.vpc.private_subnets

  # Auto Scaling Group settings
  min_size         = var.asg_min_size
  max_size         = var.asg_max_size
  desired_capacity = var.asg_desired_capacity

  # Health check
  health_check_type         = "ELB"
  health_check_grace_period = 300

  # Target group ARNs
  target_group_arns = [aws_lb_target_group.app.arn]

  # User data script to install Apache
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    project_name = var.project_name
  }))

  # Tags
  tags = {
    Name        = "${var.project_name}-asg"
    Environment = var.environment
    Project     = var.project_name
  }
}

# Data source for latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
