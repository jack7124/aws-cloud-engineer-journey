# General configuration

variable "aws_region" {
  description = "AWS region for PropertyLite infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Resource naming prefix"
  type        = string
  default     = "propertylite"
}

# Networking

variable "vpc_cidr" {
  description = "CIDR block for the PropertyLite VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "availability_zones" {
  description = "Availability Zones used by the application"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnets" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "private_subnets" {
  description = "Private application subnet CIDR blocks"
  type        = list(string)
  default     = ["10.1.10.0/24", "10.1.20.0/24"]
}

variable "database_subnets" {
  description = "Private database subnet CIDR blocks"
  type        = list(string)
  default     = ["10.1.100.0/24", "10.1.101.0/24"]
}

# ECS configuration

variable "container_port" {
  description = "Port exposed by the Flask application"
  type        = number
  default     = 8080
}

variable "ecs_cpu" {
  description = "CPU units allocated to each Fargate task"
  type        = number
  default     = 256
}

variable "ecs_memory" {
  description = "Memory allocated to each Fargate task in MiB"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of running ECS tasks"
  type        = number
  default     = 2
}

# Database configuration

variable "db_name" {
  description = "PropertyLite MySQL database name"
  type        = string
  default     = "propertylite"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS storage allocation in GiB"
  type        = number
  default     = 20
}

variable "db_port" {
  description = "MySQL database port"
  type        = number
  default     = 3306
}

variable "demo_cidr" {
  description = "Public IPv4 CIDR permitted to access PropertyLite"
  type        = string
}

variable "image_tag" {
  description = "Initial PropertyLite container image tag"
  type        = string
}

variable "alert_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
  sensitive   = true
}