# RDS database subnet group

resource "aws_db_subnet_group" "main" {
  name        = "${local.name}-db-subnet-group"
  description = "Private database subnets for PropertyLite"

  subnet_ids = aws_subnet.database[*].id

  tags = {
    Name = "${local.name}-db-subnet-group"
  }
}

# PropertyLite RDS MySQL instance

resource "aws_db_instance" "main" {
  identifier = local.db_identifier

  # Database engine

  engine         = "mysql"
  engine_version = "8.4"
  instance_class = var.db_instance_class

  # Storage

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  # Database configuration

  db_name  = var.db_name
  username = "admin"
  port     = var.db_port

  # AWS Secrets Manager integration

  manage_master_user_password = true

  # Networking

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  # Availability and backups

  multi_az                = false
  backup_retention_period = 1
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:05:00-sun:06:00"

  # Lab lifecycle configuration

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = local.db_identifier
  }
}