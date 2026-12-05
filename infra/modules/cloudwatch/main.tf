locals {
  prefix         = "${var.project_name}-${var.environment}"
  log_group_name = "/aws/ecs/${local.prefix}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_cloudwatch_log_group" "ecs" {
  name              = local.log_group_name
  retention_in_days = var.retention_in_days

  tags = merge(local.common_tags, {
    Name = local.log_group_name
  })
}
