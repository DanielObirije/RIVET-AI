locals {
  #ALB and target group names must be unique per region per account
  web_alb_name = "${var.project_name}-${var.environment}-web-alb"
  web_tg_name  = "${var.project_name}-${var.environment}-web-tg"
  app_alb_name = "${var.project_name}-${var.environment}-app-alb"
  app_tg_name  = "${var.project_name}-${var.environment}-app-tg"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

check "name_length" {
  assert {
    condition     = alltrue([for name in [local.web_alb_name, local.web_tg_name, local.app_alb_name, local.app_tg_name] : length(name) <= 32])
    error_message = "ALB and target group names are capped at 32 characters, so project_name plus environment must fit in 20."
  }
}
