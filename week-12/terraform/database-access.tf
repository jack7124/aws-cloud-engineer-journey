# Enable temporary database administration

variable "enable_db_access" {
  description = "Enable temporary SSM database administration instance"
  type        = bool
  default     = false
}

# Retrieve Amazon Linux 2023 AMI

data "aws_ssm_parameter" "amazon_linux" {
  count = var.enable_db_access ? 1 : 0

  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# EC2 IAM role

resource "aws_iam_role" "db_access" {
  count = var.enable_db_access ? 1 : 0

  name = "${local.name}-db-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Systems Manager permissions

resource "aws_iam_role_policy_attachment" "db_access" {
  count = var.enable_db_access ? 1 : 0

  role = aws_iam_role.db_access[0].name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# EC2 instance profile

resource "aws_iam_instance_profile" "db_access" {
  count = var.enable_db_access ? 1 : 0

  name = "${local.name}-db-access-profile"
  role = aws_iam_role.db_access[0].name
}

# Temporary administration security group

resource "aws_security_group" "db_access" {
  count = var.enable_db_access ? 1 : 0

  name        = "${local.name}-db-access-sg"
  description = "Temporary database administration through SSM"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-db-access-sg"
  }
}

# Allow outbound HTTPS to Systems Manager

resource "aws_vpc_security_group_egress_rule" "db_access_https" {
  count = var.enable_db_access ? 1 : 0

  security_group_id = aws_security_group.db_access[0].id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "Allow Systems Manager connectivity"
}

# Allow outbound MySQL to RDS

resource "aws_vpc_security_group_egress_rule" "db_access_mysql" {
  count = var.enable_db_access ? 1 : 0

  security_group_id = aws_security_group.db_access[0].id

  referenced_security_group_id = aws_security_group.rds.id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port

  description = "Allow temporary database administration"
}

# Allow inbound MySQL from administration instance

resource "aws_vpc_security_group_ingress_rule" "rds_from_db_access" {
  count = var.enable_db_access ? 1 : 0

  security_group_id = aws_security_group.rds.id

  referenced_security_group_id = aws_security_group.db_access[0].id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port

  description = "Allow MySQL from temporary SSM instance"
}

# Temporary EC2 instance

resource "aws_instance" "db_access" {
  count = var.enable_db_access ? 1 : 0

  ami           = data.aws_ssm_parameter.amazon_linux[0].value
  instance_type = "t3.micro"

  subnet_id = aws_subnet.private[0].id

  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.db_access[0].id
  ]

  iam_instance_profile = aws_iam_instance_profile.db_access[0].name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.db_access,
    aws_route.private_internet,
    aws_route_table_association.private,
    aws_vpc_security_group_egress_rule.db_access_https
  ]

  tags = {
    Name = "${local.name}-db-access"
  }
}

# Instance ID for SSM connections

output "db_access_instance_id" {
  description = "Temporary SSM database administration instance"

  value = var.enable_db_access ? aws_instance.db_access[0].id : null
}