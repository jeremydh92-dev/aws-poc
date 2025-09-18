# Operational Runbook

## Environment Deployment Guide

### Prerequisites

**Required Tools**:
- Terraform v1.3.0 or higher
- AWS CLI v2 configured with appropriate credentials
- Git for version control
- Text editor (VS Code recommended)

**AWS Account Requirements**:
- S3 bucket: `terraform-coalf` for state storage
- DynamoDB table: `terraform-locks` for state locking
- IAM permissions for EC2, VPC, ELB, Auto Scaling, and CloudWatch

**Network Requirements**:
- Outbound internet access for Terraform downloads
- Port 443 access to AWS APIs
- SSH access from your IP (110.93.227.174/32) to management instance

### Initial Deployment Steps

**1. Clone and Setup**:
```bash
git clone <repository-url>
cd iac-cf
```

**2. Configure AWS Credentials**:
```bash
aws configure
# Enter Access Key ID, Secret Access Key, Region (us-east-1), Output format (json)
```

**3. Verify Backend Configuration**:
```bash
# Ensure S3 bucket exists
aws s3 ls s3://terraform-coalf

# Ensure DynamoDB table exists
aws dynamodb describe-table --table-name terraform-locks
```

**4. Initialize Terraform**:
```bash
terraform init
```

**5. Review Configuration**:
```bash
terraform plan
```

**6. Deploy Infrastructure**:
```bash
terraform apply
# Type 'yes' when prompted
```

**7. Verify Deployment**:
```bash
terraform output
```
