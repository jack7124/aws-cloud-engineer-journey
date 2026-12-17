# PropertyLite ECS container logs

resource "aws_cloudwatch_log_group" "ecs" {
  name              = local.log_group_name
  retention_in_days = 7

  tags = {
    Name = "${local.name}-ecs-logs"
  }
}

# SNS topic for CloudWatch alarm notifications

resource "aws_sns_topic" "alerts" {
  name = "${local.name}-alerts"

  tags = {
    Name = "${local.name}-alerts"
  }
}

# Email notification subscription

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# ECS CPU utilization alarm

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name = "${local.name}-high-cpu"

  alarm_description = "ECS CPU utilization exceeds 70 percent for two consecutive minutes"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"

  comparison_operator = "GreaterThanThreshold"

  threshold           = 70
  evaluation_periods  = 2
  datapoints_to_alarm = 2

  period    = 60
  statistic = "Average"

  treat_missing_data = "missing"

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.app.name
  }

  alarm_actions = [
    aws_sns_topic.alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.alerts.arn
  ]

  tags = {
    Name = "${local.name}-high-cpu"
  }
}

# PropertyLite CloudWatch dashboard

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${local.name}-dashboard"

  dashboard_body = jsonencode({

    start = "-PT1H"

    widgets = [

      # ECS CPU utilization

      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS CPU Utilization (%)"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              aws_ecs_cluster.main.name,
              "ServiceName",
              aws_ecs_service.app.name
            ]
          ]

          annotations = {
            horizontal = [
              {
                label = "CPU Alarm Threshold"
                value = 70
                color = "#d62728"
              }
            ]
          }

          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      # ECS memory utilization

      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS Memory Utilization (%)"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/ECS",
              "MemoryUtilization",
              "ClusterName",
              aws_ecs_cluster.main.name,
              "ServiceName",
              aws_ecs_service.app.name
            ]
          ]

          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      # ALB incoming requests

      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "ALB Requests per Minute"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer",
              aws_lb.main.arn_suffix
            ]
          ]

          yAxis = {
            left = {
              min = 0
            }
          }
        }
      },

      # Healthy ECS targets

      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Healthy ECS Targets"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Minimum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "HealthyHostCount",
              "LoadBalancer",
              aws_lb.main.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.app.arn_suffix
            ]
          ]

          yAxis = {
            left = {
              min = 0
            }
          }
        }
      },

      # RDS CPU utilization

      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "RDS CPU Utilization (%)"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/RDS",
              "CPUUtilization",
              "DBInstanceIdentifier",
              aws_db_instance.main.identifier
            ]
          ]

          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      # RDS database connections

      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "RDS Database Connections"
          region = var.aws_region
          view   = "timeSeries"
          period = 60
          stat   = "Maximum"

          metrics = [
            [
              "AWS/RDS",
              "DatabaseConnections",
              "DBInstanceIdentifier",
              aws_db_instance.main.identifier
            ]
          ]

          yAxis = {
            left = {
              min = 0
            }
          }
        }
      }
    ]
  })
}

