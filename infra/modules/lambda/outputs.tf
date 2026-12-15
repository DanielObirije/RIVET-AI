output "function_arn" {
  description = "ARN of the Slack notifier function, subscribed to the alerts topic"
  value       = aws_lambda_function.slack_alert.arn
}

output "function_name" {
  description = "Name of the Slack notifier function, used as the FunctionName alarm dimension"
  value       = aws_lambda_function.slack_alert.function_name
}
