output "execution_role_arn" {
  description = "ARN of the role ECS uses to pull images and write logs"
  value       = aws_iam_role.execution.arn
}

output "execution_role_name" {
  description = "Name of the role ECS uses to pull images and write logs"
  value       = aws_iam_role.execution.name
}

output "task_role_arn" {
  description = "ARN of the role the running container assumes for S3 and SQS calls"
  value       = aws_iam_role.task.arn
}

output "task_role_name" {
  description = "Name of the role the running container assumes for S3 and SQS calls"
  value       = aws_iam_role.task.name
}

output "slack_lambda_role_arn" {
  description = "ARN of the role the alerts Lambda assumes to read the Slack webhook secret"
  value       = aws_iam_role.slack_lambda.arn
}

output "slack_lambda_role_name" {
  description = "Name of the role the alerts Lambda assumes"
  value       = aws_iam_role.slack_lambda.name
}
