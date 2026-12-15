# PropertyLite ECS container logs

resource "aws_cloudwatch_log_group" "ecs" {
  name              = local.log_group_name
  retention_in_days = 7

  tags = {
    Name = "${local.name}-ecs-logs"
  }
}