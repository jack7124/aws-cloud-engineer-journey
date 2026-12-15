# PropertyLite container image repository

resource "aws_ecr_repository" "app" {
  name                 = local.ecr_name
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  force_delete = true

  tags = {
    Name = local.ecr_name
  }
}