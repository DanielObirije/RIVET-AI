locals {
  prefix                 = "${var.project_name}-${var.environment}"
  task_definition_family = "${local.prefix}-${var.service_name}"
  service_name           = "${local.prefix}-${var.service_name}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "aws_region" "current" {}

check "one_source_per_variable" {
  assert {
    condition = length(setintersection(
      keys(var.secrets),
      keys(var.container_environment),
    )) == 0
    error_message = "A variable cannot be both a secret and a plain environment variable; keep DATABASE_URL and DEEPSEEK_API_KEY in `secrets` only."
  }
}

resource "aws_ecs_task_definition" "main" {
  family                   = local.task_definition_family
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.service_name
      image     = "${var.repository_url}:${var.image_tag}"
      essential = true

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = var.log_group_name
          "awslogs-region"        = data.aws_region.current.region
          "awslogs-stream-prefix" = var.service_name
        }
      }

      portMappings = var.container_port == null ? [] : [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]

      environment = [
        for name, value in var.container_environment : {
          name  = name
          value = value
        }
      ]

      secrets = [
        for name, secret_ref in var.secrets : {
          name      = name
          valueFrom = secret_ref
        }
      ]
    }
  ])

  tags = merge(local.common_tags, {
    Name = local.task_definition_family
  })
}

resource "aws_ecs_service" "main" {
  name            = local.service_name
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  health_check_grace_period_seconds = 120

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = var.assign_public_ip
  }

  dynamic "load_balancer" {
    for_each = var.target_group_arn == null ? [] : [var.target_group_arn]

    content {
      target_group_arn = load_balancer.value
      container_name   = var.service_name
      container_port   = var.container_port
    }
  }

  tags = merge(local.common_tags, {
    Name = local.service_name
  })
}
