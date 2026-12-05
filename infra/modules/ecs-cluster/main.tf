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

  tags = merge(local.common_tags, {
    Name = local.cluster_name
  })
}