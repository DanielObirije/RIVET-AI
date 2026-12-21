resource "aws_cloudwatch_metric_alarm" "ec2_status_check" {
  count = var.ec2_instance_id == null ? 0 : 1

  alarm_name = "${local.prefix}-ec2-status-check"

  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = {
    InstanceId = var.ec2_instance_id
  }

  alarm_description = "The ops EC2 instance failed an instance or system status check"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu" {
  count = var.ec2_instance_id == null ? 0 : 1

  alarm_name = "${local.prefix}-ec2-cpu"

  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = var.ec2_cpu_threshold
  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    InstanceId = var.ec2_instance_id
  }

  alarm_description = "Ops EC2 CPU utilization is above ${var.ec2_cpu_threshold}%"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}
