locals {
  prefix = "${var.project_name}-${var.environment}"

  cluster_name           = "${local.prefix}-cluster"
  task_definition_family = "${local.prefix}-${var.service_name}"
  service_name           = "${local.prefix}-${var.service_name}"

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

resource "aws_ecs_task_definition" "main" {
  family                   = local.task_definition_family
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn

  container_definitions = jsonencode([
    {
      name      = var.service_name
      image     = "${var.repository_url}:${var.image_tag}"
      essential = true

      portMappings = var.container_port == null ? [] : [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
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
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = var.assign_public_ip
  }

  tags = merge(local.common_tags, {
    Name = local.service_name
  })
}
