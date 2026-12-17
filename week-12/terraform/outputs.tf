output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "project_name" {
  description = "PropertyLite resource prefix"
  value       = var.project_name
}

output "vpc_id" {
  description = "PropertyLite VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private application subnet IDs"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "Database subnet IDs"
  value       = aws_subnet.database[*].id
}

output "nat_gateway_ip" {
  description = "NAT Gateway public IPv4 address"
  value       = aws_eip.nat.public_ip
}

output "alb_security_group_id" {
  description = "Application Load Balancer security group ID"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "ECS Fargate security group ID"
  value       = aws_security_group.ecs.id
}

output "rds_security_group_id" {
  description = "RDS MySQL security group ID"
  value       = aws_security_group.rds.id
}


# RDS outputs

output "rds_endpoint" {
  description = "RDS database endpoint including port"
  value       = aws_db_instance.main.endpoint
}

output "rds_address" {
  description = "RDS database hostname"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "RDS MySQL port"
  value       = aws_db_instance.main.port
}

output "rds_identifier" {
  description = "RDS database instance identifier"
  value       = aws_db_instance.main.identifier
}

# Secrets Manager outputs

output "rds_master_secret_arn" {
  description = "ARN of the RDS-managed master secret"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}

output "app_db_secret_arn" {
  description = "ARN of the PropertyLite application secret"
  value       = aws_secretsmanager_secret.app_db.arn
}

output "ecr_repository_url" {
  description = "PropertyLite ECR repository URL"
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_execution_role_arn" {
  description = "ECS execution role ARN"
  value       = aws_iam_role.ecs_execution.arn
}

output "ecs_log_group" {
  description = "CloudWatch ECS log group"
  value       = aws_cloudwatch_log_group.ecs.name
}

# Application Load Balancer

output "alb_dns_name" {
  description = "PropertyLite ALB DNS name"
  value       = aws_lb.main.dns_name
}

output "application_url" {
  description = "PropertyLite application URL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "target_group_arn" {
  description = "PropertyLite target group ARN"
  value       = aws_lb_target_group.app.arn
}

# ECS

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.app.name
}

output "ecs_task_definition_arn" {
  description = "Initial Terraform-managed task definition ARN"
  value       = aws_ecs_task_definition.app.arn
}

output "github_actions_role_arn" {
  description = "GitHub Actions OIDC deployment role"
  value       = aws_iam_role.github_actions.arn
}

output "cloudwatch_dashboard_name" {
  description = "PropertyLite CloudWatch dashboard"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "cloudwatch_alarm_name" {
  description = "PropertyLite ECS CPU alarm"
  value       = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}

output "sns_topic_arn" {
  description = "PropertyLite notification topic"
  value       = aws_sns_topic.alerts.arn
}