resource "aws_cloudwatch_metric_alarm" "jobs_queue_oldest_message" {
  count = var.jobs_queue_name == null ? 0 : 1

  alarm_name = "${local.prefix}-jobs-queue-oldest-message"

  namespace           = "AWS/SQS"
  metric_name         = "ApproximateAgeOfOldestMessage"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.jobs_queue_age_threshold_seconds
  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    QueueName = var.jobs_queue_name
  }

  alarm_description = "The oldest job in ${var.jobs_queue_name} has waited more than ${var.jobs_queue_age_threshold_seconds} seconds"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}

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
