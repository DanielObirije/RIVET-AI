resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  count = var.lambda_function_name == null ? 0 : 1

  alarm_name = "${local.prefix}-${var.lambda_function_name}-errors"

  namespace          = "AWS/Lambda"
  metric_name        = "Errors"
  statistic          = "Sum"
  period             = 300
  evaluation_periods = 1
  threshold          = 0

  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    FunctionName = var.lambda_function_name
  }

  alarm_description = "The notifier Lambda raised at least one error"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  count = var.lambda_function_name == null ? 0 : 1

  alarm_name = "${local.prefix}-${var.lambda_function_name}-throttles"

  namespace          = "AWS/Lambda"
  metric_name        = "Throttles"
  statistic          = "Sum"
  period             = 300
  evaluation_periods = 1
  threshold          = 0

  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    FunctionName = var.lambda_function_name
  }

  alarm_description = "The notifier Lambda is being throttled on concurrency"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}
