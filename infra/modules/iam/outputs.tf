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

output "ec2_role_arn" {
  description = "ARN of the role the ops instance assumes to read secrets and use SSM"
  value       = aws_iam_role.ec2.arn
}

output "ec2_role_name" {
  description = "Name of the role the ops instance assumes"
  value       = aws_iam_role.ec2.name
}

output "ec2_instance_profile_name" {
  description = "Name of the instance profile attached to the ops instance"
  value       = aws_iam_instance_profile.ec2.name
}
