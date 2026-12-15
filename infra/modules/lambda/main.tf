locals {
  prefix        = "${var.project_name}-${var.environment}"
  function_name = "${local.prefix}-slack-alert"
  source_dir    = "${path.module}/../../lambda/slack-alert"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "archive_file" "slack_alert" {
  type        = "zip"
  source_file = "${local.source_dir}/lambda_function.py"
  output_path = "${path.root}/slack-alert.zip"
}

resource "aws_lambda_function" "slack_alert" {
  function_name = local.function_name
  description   = "Posts CloudWatch alarms to the Slack webhook stored in Secrets Manager"
  role          = var.execution_role_arn
  handler       = "lambda_function.lambda_handler"
  runtime       = var.runtime
  timeout       = var.timeout_seconds

  filename         = data.archive_file.slack_alert.output_path
  source_code_hash = data.archive_file.slack_alert.output_base64sha256

  environment {
    variables = {
      SLACK_WEBHOOK_SECRET_ARN = var.slack_webhook_secret_arn
    }
  }

  tags = merge(local.common_tags, {
    Name = local.function_name
  })
}
