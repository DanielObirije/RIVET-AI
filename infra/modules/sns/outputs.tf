output "topic_arn" {
  description = "ARN every CloudWatch alarm publishes to"
  value       = aws_sns_topic.alerts.arn
}
