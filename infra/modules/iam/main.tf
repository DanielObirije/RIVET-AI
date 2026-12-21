locals {
  role_name                 = "${var.project_name}-${var.environment}-ecs-execution-role"
  task_role_name            = "${var.project_name}-${var.environment}-ecs-task-role"
  slack_lambda_role_name    = "${var.project_name}-${var.environment}-slack-alert-lambda-role"
  ec2_role_name             = "${var.project_name}-${var.environment}-ec2-role"
  ec2_instance_profile_name = "${var.project_name}-${var.environment}-ec2-profile"
  execution_policy_arn      = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  lambda_logs_policy_arn    = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  ec2_ssm_policy_arn        = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# both roles are assumed by the ECS agent and by the container respectively
data "aws_iam_policy_document" "ecs_tasks_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = local.role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = merge(local.common_tags, {
    Name = local.role_name
  })

  lifecycle {
    precondition {
      condition     = length(local.role_name) <= 64
      error_message = "IAM role names are capped at 64 characters, so project_name plus environment must fit in 45."
    }
  }
}

resource "aws_iam_role_policy_attachment" "execution_managed" {
  role       = aws_iam_role.execution.name
  policy_arn = local.execution_policy_arn
}

# the ECS agent injects `secrets` before the container starts, using this role
data "aws_iam_policy_document" "execution_secrets" {
  count = length(var.secret_arns) > 0 ? 1 : 0

  statement {
    sid       = "ReadInjectedSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = var.secret_arns
  }
}

resource "aws_iam_role_policy" "execution_secrets" {
  count = length(var.secret_arns) > 0 ? 1 : 0

  name   = "${var.project_name}-${var.environment}-ecs-execution-secrets"
  role   = aws_iam_role.execution.id
  policy = data.aws_iam_policy_document.execution_secrets[0].json
}

resource "aws_iam_role" "task" {
  name               = local.task_role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = merge(local.common_tags, {
    Name = local.task_role_name
  })

  lifecycle {
    precondition {
      condition     = length(local.task_role_name) <= 64
      error_message = "IAM role names are capped at 64 characters, so project_name plus environment must fit in 45."
    }
  }
}

data "aws_iam_policy_document" "task" {
  statement {
    sid       = "ListBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.s3_bucket_arn]
  }

  statement {
    sid    = "ObjectAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["${var.s3_bucket_arn}/*"]
  }

  statement {
    sid    = "QueueAccess"
    effect = "Allow"
    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ChangeMessageVisibility",
    ]
    resources = [var.sqs_queue_arn]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.project_name}-${var.environment}-ecs-task-policy"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task.json
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "slack_lambda_secrets" {
  statement {
    sid       = "ReadSlackWebhook"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.slack_webhook_secret_arn]
  }
}

resource "aws_iam_role" "slack_lambda" {
  name               = local.slack_lambda_role_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json

  tags = merge(local.common_tags, {
    Name = local.slack_lambda_role_name
  })
}

resource "aws_iam_role_policy_attachment" "slack_lambda_logs" {
  role       = aws_iam_role.slack_lambda.name
  policy_arn = local.lambda_logs_policy_arn
}

resource "aws_iam_role_policy" "slack_lambda_secrets" {
  name   = "${var.project_name}-${var.environment}-slack-alert-lambda-secrets"
  role   = aws_iam_role.slack_lambda.id
  policy = data.aws_iam_policy_document.slack_lambda_secrets.json
}


data "aws_iam_policy_document" "ec2_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ec2_read_secrets" {
  count = length(var.ops_read_secret_arns) > 0 ? 1 : 0

  statement {
    sid       = "ReadOpsSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = var.ops_read_secret_arns
  }
}

data "aws_iam_policy_document" "ec2_write_secrets" {
  count = length(var.ops_write_secret_arns) > 0 ? 1 : 0

  statement {
    sid       = "ReadWriteOpsGeneratedSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:PutSecretValue"]
    resources = var.ops_write_secret_arns
  }
}

resource "aws_iam_role" "ec2" {
  name               = local.ec2_role_name
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = merge(local.common_tags, {
    Name = local.ec2_role_name
  })

  lifecycle {
    precondition {
      condition     = length(local.ec2_role_name) <= 64
      error_message = "IAM role names are capped at 64 characters, so project_name plus environment must fit in 45."
    }
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = local.ec2_ssm_policy_arn
}

resource "aws_iam_role_policy" "ec2_read_secrets" {
  count = length(var.ops_read_secret_arns) > 0 ? 1 : 0

  name   = "${var.project_name}-${var.environment}-ec2-read-secrets"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_read_secrets[0].json
}

resource "aws_iam_role_policy" "ec2_write_secrets" {
  count = length(var.ops_write_secret_arns) > 0 ? 1 : 0

  name   = "${var.project_name}-${var.environment}-ec2-write-secrets"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_write_secrets[0].json
}

resource "aws_iam_instance_profile" "ec2" {
  name = local.ec2_instance_profile_name
  role = aws_iam_role.ec2.name

  tags = merge(local.common_tags, {
    Name = local.ec2_instance_profile_name
  })
}