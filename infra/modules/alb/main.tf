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

resource "aws_lb" "web" {
  name               = local.web_alb_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.web_security_group_id]
  subnets            = var.public_subnet_ids

  tags = merge(local.common_tags, {
    Name = local.web_alb_name
  })
}

resource "aws_lb_target_group" "web" {
  name        = local.web_tg_name
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
  }

  tags = merge(local.common_tags, {
    Name = local.web_tg_name
  })
}

resource "aws_lb_listener" "web" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }

  tags = merge(local.common_tags, {
    Name = "${local.web_alb_name}-listener"
  })
}

resource "aws_lb_listener_rule" "api" {
  listener_arn = aws_lb_listener.web.arn
  priority     = 10

  # the browser calls the API directly, so /api/* must leave the web tier for
  # the API target group; the internal load balancer is not reachable from outside
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.web_alb_name}-api-rule"
  })
}

resource "aws_lb" "app" {
  name               = local.app_alb_name
  internal           = true
  load_balancer_type = "application"
  security_groups    = [var.app_security_group_id]
  subnets            = var.private_app_subnet_ids

  tags = merge(local.common_tags, {
    Name = local.app_alb_name
  })
}

resource "aws_lb_target_group" "app" {
  name        = local.app_tg_name
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path                = "/ready"
    protocol            = "HTTP"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
  }

  tags = merge(local.common_tags, {
    Name = local.app_tg_name
  })
}

resource "aws_lb_listener" "app" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = merge(local.common_tags, {
    Name = "${local.app_alb_name}-listener"
  })
}
