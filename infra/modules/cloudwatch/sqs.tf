resource "aws_cloudwatch_metric_alarm" "jobs_dlq_messages" {
  alarm_name = "${local.prefix}-jobs-dlq-messages"

  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = {
    QueueName = var.dlq_queue_name
  }

  alarm_description = "A job message reached ${var.dlq_queue_name} after exhausting its retries"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}
