locals {
  prefix     = "${var.project_name}-${var.environment}"
  topic_name = "${local.prefix}-alerts"

  # the topic is useful on its own, so the subscription is opt-in: no Lambda
  # ARN means alarms are still raised, they just page nobody
  deliver_to_lambda = var.lambda_function_arn != null

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

check "lambda_delivery" {
  assert {
    condition     = var.lambda_function_arn == null || var.lambda_function_name != null
    error_message = "lambda_function_name is required whenever lambda_function_arn is set, because the invoke permission needs both."
  }
}

resource "aws_sns_topic" "alerts" {
  name = local.topic_name

  tags = merge(local.common_tags, {
    Name = local.topic_name
  })
}

resource "aws_lambda_permission" "sns" {
  count = local.deliver_to_lambda ? 1 : 0

  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alerts.arn
}

resource "aws_sns_topic_subscription" "lambda" {
  count = local.deliver_to_lambda ? 1 : 0

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "lambda"
  endpoint  = var.lambda_function_arn

  depends_on = [aws_lambda_permission.sns]
}
