# Infrastructure Improvement Plan

## Priority Matrix and Implementation Roadmap

### Critical Priority

#### 1. SSH Key Security Enhancement
**Priority**: Critical
**Effort**: Low
**Impact**: High

**Current State**: Private key stored in plain text, no rotation mechanism
**Target State**: Automated key rotation with secure storage

**Implementation**:
- Migrate to AWS Systems Manager Session Manager
- Implement IAM roles for instance access
- Remove SSH key dependency for management access

**Code Changes**:
```hcl
# Add Session Manager policy to management instance
resource "aws_iam_role_policy_attachment" "session_manager" {
  role       = aws_iam_role.management_instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
```

#### 2. Multi-AZ NAT Gateway Configuration
**Priority**: Critical
**Effort**: Medium
**Impact**: High

**Current State**: Single NAT Gateway creates SPOF
**Target State**: NAT Gateway in each AZ for high availability

**Implementation**:
- Deploy NAT Gateway in each AZ
- Update route tables for AZ-specific routing
- Implement cost monitoring for NAT Gateway usage

**Code Changes**:
```hcl
# Update VPC module configuration
module "vpc" {
  # ... existing configuration ...
  enable_nat_gateway = true
  single_nat_gateway = false  # Enable multi-AZ NAT Gateways
  one_nat_gateway_per_az = true
}
```

### High Priority

#### 3. Comprehensive Monitoring Implementation
**Priority**: High
**Effort**: Medium
**Impact**: High

**Current State**: No proactive monitoring or alerting
**Target State**: Full observability with automated alerting

**Implementation**:
- CloudWatch alarms for all critical metrics
- Custom metrics for application health
- SNS notifications for critical alerts
- CloudWatch dashboard for operational visibility

**Code Changes**:
```hcl
# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "asg_high_cpu" {
  alarm_name          = "ASG-High-CPU"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ASG CPU utilization"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  
  dimensions = {
    AutoScalingGroupName = module.asg.autoscaling_group_name
  }
}
```

#### 4. Security Group Hardening
**Priority**: High
**Effort**: Low
**Impact**: Medium

**Current State**: Overly permissive outbound rules
**Target State**: Least privilege access with specific port restrictions

**Implementation**:
- Restrict outbound traffic to specific ports
- Implement egress rules for specific destinations
- Add security group rules for HTTPS only outbound

**Code Changes**:
```hcl
# Hardened ASG Security Group
module "asg_sg" {
  # ... existing configuration ...
  
  egress_with_cidr_blocks = [
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      description = "HTTPS outbound"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      description = "HTTP outbound for package updates"
      cidr_blocks = "0.0.0.0/0"
    }
  ]
}
```

### Medium Priority

#### 5. Backup and Disaster Recovery
**Priority**: Medium
**Effort**: High
**Impact**: High

**Current State**: No backup strategy
**Target State**: Automated backups with cross-region replication

**Implementation**:
- EBS snapshot automation
- Cross-region backup replication
- RTO/RPO definition and testing
- Automated restore procedures

#### 6. Cost Optimization Implementation
**Priority**: Medium
**Effort**: Medium
**Impact**: Medium

**Current State**: On-demand pricing for all resources
**Target State**: Optimized costs with reserved instances and spot fleets

**Implementation**:
- Reserved instance analysis and purchase
- Spot instance integration for ASG
- S3 lifecycle policies
- Cost allocation tags

### Low Priority

#### 7. Advanced Security Features
**Priority**: Low
**Effort**: High
**Impact**: Medium

**Implementation**:
- AWS WAF integration
- VPC Flow Logs analysis
- Security scanning automation
- Compliance framework implementation

#### 8. Operational Excellence
**Priority**: Low
**Effort**: High
**Impact**: Medium

**Implementation**:
- Infrastructure as Code best practices
- Automated testing pipeline
- Configuration management tools
- Documentation automation

## Specific Code Implementations

### 1. CloudWatch Monitoring Stack

```hcl
# SNS Topic for Alerts
resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", module.asg.autoscaling_group_name],
            [".", "NetworkIn", ".", "."],
            [".", "NetworkOut", ".", "."]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "ASG Metrics"
          period  = 300
        }
      }
    ]
  })
}

# ALB Target Health Alarm
resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_targets" {
  alarm_name          = "ALB-Unhealthy-Targets"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = "60"
  statistic           = "Average"
  threshold           = "0"
  alarm_description   = "This metric monitors ALB unhealthy targets"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    TargetGroup  = aws_lb_target_group.app.arn_suffix
    LoadBalancer = module.alb.arn_suffix
  }
}
```

### 2. Enhanced Security Configuration

```hcl
# VPC Flow Logs
resource "aws_flow_log" "vpc_flow_log" {
  iam_role_arn    = aws_iam_role.flow_logs.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_logs.arn
  traffic_type    = "ALL"
  vpc_id          = module.vpc.vpc_id
}

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/flowlogs"
  retention_in_days = 30
}

# EBS Encryption
resource "aws_ebs_encryption_by_default" "default" {
  enabled = true
}

# WAF for ALB
resource "aws_wafv2_web_acl" "alb_waf" {
  name  = "${var.project_name}-alb-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "CommonRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "ALBWAFMetric"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_association" "alb_waf_association" {
  resource_arn = module.alb.arn
  web_acl_arn  = aws_wafv2_web_acl.alb_waf.arn
}
```

## Implementation Timeline

### Phase 1: Critical Security
- Day 1-3: SSH key security enhancement
- Day 4-7: Multi-AZ NAT Gateway deployment
- Day 8-10: Security group hardening
- Day 11-14: Basic monitoring implementation

### Phase 2: Monitoring and Alerting
- Day 15-18: CloudWatch alarms configuration
- Day 19-21: SNS notification setup
- Day 22-25: Dashboard creation
- Day 26-28: Alert testing and tuning

### Phase 3: Backup and Recovery
- Day 29-32: Backup strategy design
- Day 33-35: EBS snapshot automation
- Day 36-38: Cross-region replication
- Day 39-42: Restore testing

### Phase 4: Cost Optimization
- Day 43-45: Cost analysis and right-sizing
- Day 46-48: Reserved instance planning
- Day 49-51: Spot instance integration
- Day 52-56: Cost monitoring implementation

## Success Metrics

### Security Metrics
- Zero unauthorized access incidents
- 100% of critical vulnerabilities patched within 30 days
- All security groups follow least privilege principle
- Complete audit trail for all administrative actions

### Availability Metrics
- 99.9% uptime for critical services
- Mean Time to Recovery (MTTR) < 15 minutes
- Mean Time to Detection (MTTD) < 5 minutes
- Zero single points of failure

### Cost Metrics
- 30% reduction in monthly infrastructure costs
- 100% of resources properly tagged for cost allocation
- Reserved instance utilization > 80%
- Spot instance usage > 50% for fault-tolerant workloads

### Operational Metrics
- All changes deployed through Infrastructure as Code
- 100% of incidents have documented runbooks
- Mean Time to Resolution (MTTR) < 30 minutes
- Zero manual configuration drift

This improvement plan provides a structured approach to enhancing the infrastructure's security, availability, and cost-effectiveness while maintaining operational excellence.
