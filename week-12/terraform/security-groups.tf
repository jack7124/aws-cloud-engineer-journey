# Application Load Balancer security group

resource "aws_security_group" "alb" {
  name        = "${local.name}-alb-sg"
  description = "Security group for the public Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-alb-sg"
  }
}

# ECS Fargate security group

resource "aws_security_group" "ecs" {
  name        = "${local.name}-ecs-sg"
  description = "Security group for PropertyLite ECS tasks"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-ecs-sg"
  }
}

# RDS security group

resource "aws_security_group" "rds" {
  name        = "${local.name}-rds-sg"
  description = "Security group for PropertyLite MySQL database"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-rds-sg"
  }
}

# Allow public HTTP requests to the ALB

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  description = "Allow inbound HTTP traffic"

  cidr_ipv4   = var.demo_cidr
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
}

# Allow ALB requests and health checks to ECS

resource "aws_vpc_security_group_egress_rule" "alb_to_ecs" {
  security_group_id = aws_security_group.alb.id

  description = "Allow HTTP traffic and health checks to ECS"

  referenced_security_group_id = aws_security_group.ecs.id

  ip_protocol = "tcp"
  from_port   = var.container_port
  to_port     = var.container_port
}

# Allow application requests from the ALB

resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id = aws_security_group.ecs.id

  description = "Allow application traffic from the ALB"

  referenced_security_group_id = aws_security_group.alb.id

  ip_protocol = "tcp"
  from_port   = var.container_port
  to_port     = var.container_port
}

# Allow ECS to connect to MySQL

resource "aws_vpc_security_group_egress_rule" "ecs_to_rds" {
  security_group_id = aws_security_group.ecs.id

  description = "Allow MySQL connections to RDS"

  referenced_security_group_id = aws_security_group.rds.id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port
}

# Allow ECS to reach AWS service endpoints

resource "aws_vpc_security_group_egress_rule" "ecs_https" {
  security_group_id = aws_security_group.ecs.id

  description = "Allow outbound HTTPS for AWS services"

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

# Allow MySQL connections from ECS tasks

resource "aws_vpc_security_group_ingress_rule" "rds_from_ecs" {
  security_group_id = aws_security_group.rds.id

  description = "Allow MySQL traffic from ECS"

  referenced_security_group_id = aws_security_group.ecs.id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port
}