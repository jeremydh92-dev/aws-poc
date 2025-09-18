# Management EC2 Instance using terraform-aws-modules/ec2-instance/aws
module "management_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.6.1"

  name = "${var.project_name}-management"

  # Instance configuration
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.management.key_name
  vpc_security_group_ids = [module.management_sg.security_group_id]
  subnet_id              = module.vpc.public_subnets[0]

  # Enable public IP
  associate_public_ip_address = true

  # User data for basic setup
  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y htop tree wget curl git unzip
    
    # Install AWS CLI v2
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip
    
    # Install Terraform
    wget https://releases.hashicorp.com/terraform/1.3.0/terraform_1.3.0_linux_amd64.zip
    unzip terraform_1.3.0_linux_amd64.zip
    mv terraform /usr/local/bin/
    rm terraform_1.3.0_linux_amd64.zip
    
    # Create welcome message
    cat > /etc/motd << 'MOTD_EOF'
    ╔══════════════════════════════════════════════════════════════╗
    ║                    AWS TERRAFORM POC                        ║
    ║                  Management Instance                        ║
    ╠══════════════════════════════════════════════════════════════╣
    ║  This instance can be used to manage the ASG instances.    ║
    ║  Tools installed: AWS CLI, Terraform, htop, tree, etc.    ║
    ║                                                              ║
    ║  To SSH to ASG instances, use their private IPs:           ║
    ║  ssh -i /home/ec2-user/management-key.pem ec2-user@<IP>    ║
    ╚══════════════════════════════════════════════════════════════╝
    MOTD_EOF
    
    # Create management script
    cat > /home/ec2-user/manage-asg.sh << 'SCRIPT_EOF'
    #!/bin/bash
    echo "=== ASG Management Script ==="
    echo "1. List ASG instances:"
    aws ec2 describe-instances --filters "Name=tag:Name,Values=${var.project_name}-asg-instance" --query 'Reservations[*].Instances[*].[InstanceId,PrivateIpAddress,State.Name]' --output table
    
    echo ""
    echo "2. List ALB target health:"
    aws elbv2 describe-target-health --target-group-arn $(aws elbv2 describe-target-groups --names ${var.project_name}-tg-* --query 'TargetGroups[0].TargetGroupArn' --output text)
    
    echo ""
    echo "3. Get ALB DNS name:"
    aws elbv2 describe-load-balancers --names poc-alb-* --query 'LoadBalancers[0].DNSName' --output text
    SCRIPT_EOF
    
    chmod +x /home/ec2-user/manage-asg.sh
    chown ec2-user:ec2-user /home/ec2-user/manage-asg.sh
    
    # Set up SSH config
    mkdir -p /home/ec2-user/.ssh
    chmod 700 /home/ec2-user/.ssh
    chown ec2-user:ec2-user /home/ec2-user/.ssh
    
    cat > /home/ec2-user/.ssh/config << 'SSH_EOF'
    Host asg-*
        User ec2-user
        IdentityFile /home/ec2-user/management-key.pem
        StrictHostKeyChecking no
        UserKnownHostsFile /dev/null
    SSH_EOF
    
    chown ec2-user:ec2-user /home/ec2-user/.ssh/config
    EOF
  )

  # Tags
  tags = {
    Name        = "${var.project_name}-management"
    Environment = var.environment
    Project     = var.project_name
    Type        = "Management"
  }
}

# Key pair for management instance
resource "aws_key_pair" "management" {
  key_name   = "${var.project_name}-management-key"
  public_key = tls_private_key.management.public_key_openssh

  tags = {
    Name        = "${var.project_name}-management-key"
    Environment = var.environment
    Project     = var.project_name
  }
}

# Generate private key for management instance
resource "tls_private_key" "management" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Save private key to local file
resource "local_file" "management_private_key" {
  content  = tls_private_key.management.private_key_pem
  filename = "${path.module}/management-key.pem"
  file_permission = "0600"
}
