locals {
  name = var.project_name

  cluster_name = "${var.project_name}-cluster"
  service_name = "${var.project_name}-service"
  task_family  = "${var.project_name}-task"

  ecr_name = "${var.project_name}-api"

  alb_name = "${var.project_name}-alb"
  tg_name  = "${var.project_name}-tg"

  db_identifier = "${var.project_name}-db"

  log_group_name = "/ecs/${var.project_name}"
}