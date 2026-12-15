locals {
  prefix       = "${var.project_name}-${var.environment}"
  cluster_name = "${local.prefix}-cluster"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_ecs_cluster" "main" {
  name = local.cluster_name

  # required for MemoryUtilization, which the ECS memory alarms read
  setting {
    name  = "containerInsights"
    value = var.container_insights_enabled ? "enabled" : "disabled"
  }

  tags = merge(local.common_tags, {
    Name = local.cluster_name
  })
}