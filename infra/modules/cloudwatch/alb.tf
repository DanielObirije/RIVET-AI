locals {
  # both target groups hang off the public listener, so the API tier is measured
  # against that load balancer; the internal one carries no traffic
  alb_monitoring = {
    web = {
      alb_arn_suffix          = var.web_alb_arn_suffix
      target_group_arn_suffix = var.web_target_group_arn_suffix
    }

    api = {
      alb_arn_suffix          = var.web_alb_arn_suffix
      target_group_arn_suffix = var.app_target_group_arn_suffix
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  for_each = local.alb_monitoring

  alarm_name = "${local.prefix}-${each.key}-unhealthy-targets"

  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
    TargetGroup  = each.value.target_group_arn_suffix
  }

  alarm_description = "A ${each.key} target is failing its health check"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "target_5xx" {
  for_each = local.alb_monitoring

  alarm_name = "${local.prefix}-${each.key}-target-5xx"

  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 5
  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
    TargetGroup  = each.value.target_group_arn_suffix
  }

  alarm_description = "The ${each.key} targets returned more than 5 server errors in two minutes"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "target_latency" {
  for_each = local.alb_monitoring

  alarm_name = "${local.prefix}-${each.key}-latency"

  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 3
  threshold           = 2
  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    LoadBalancer = each.value.alb_arn_suffix
    TargetGroup  = each.value.target_group_arn_suffix
  }

  alarm_description = "Average ${each.key} target response time is above 2 seconds for 3 minutes"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]
}
