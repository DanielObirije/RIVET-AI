output "log_group_name" {
  description = "Name of the CloudWatch log group the ECS tasks write to"
  value       = aws_cloudwatch_log_group.ecs.name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group the ECS tasks write to"
  value       = aws_cloudwatch_log_group.ecs.arn
}
