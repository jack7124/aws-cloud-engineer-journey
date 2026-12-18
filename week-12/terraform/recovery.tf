# PropertyLite backup and recovery drill

variable "enable_snapshot" {
  description = "Create the recovery drill snapshot"
  type        = bool
  default     = false
}

variable "enable_restore" {
  description = "Restore the recovery drill snapshot"
  type        = bool
  default     = false
}

# Manual RDS snapshot

resource "aws_db_snapshot" "recovery" {
  count = var.enable_snapshot ? 1 : 0

  db_instance_identifier = aws_db_instance.main.identifier
  db_snapshot_identifier = "${local.name}-recovery-snapshot"

  tags = {
    Name    = "${local.name}-recovery-snapshot"
    Purpose = "Capstone recovery drill"
  }
}

# Restored RDS database instance

resource "aws_db_instance" "restored" {
  count = var.enable_restore && var.enable_snapshot ? 1 : 0

  identifier = "${local.name}-db-restored"

  snapshot_identifier = aws_db_snapshot.recovery[0].id

  instance_class = var.db_instance_class

  db_subnet_group_name = aws_db_subnet_group.main.name

  vpc_security_group_ids = [
    aws_security_group.rds.id
  ]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 0

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name    = "${local.name}-db-restored"
    Purpose = "Capstone recovery validation"
  }
}

# Recovery outputs

output "recovery_snapshot_id" {
  description = "Manual RDS recovery snapshot"

  value = var.enable_snapshot ? aws_db_snapshot.recovery[0].id : null
}

output "restored_rds_address" {
  description = "Recovered RDS database endpoint"

  value = var.enable_restore && var.enable_snapshot ? aws_db_instance.restored[0].address : null
}
