# Application database credentials

resource "aws_secretsmanager_secret" "app_db" {
  name_prefix = "${local.name}-app-db-"

  description = "Read-only MySQL credentials for PropertyLite"

  recovery_window_in_days = 7

  tags = {
    Name = "${local.name}-app-db"
  }
}