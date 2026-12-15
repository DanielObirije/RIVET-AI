output "database_secret_arn" {
  description = "ARN of the secret holding DATABASE_URL"
  value       = aws_secretsmanager_secret.database.arn
}

output "database_secret_name" {
  description = "Name of the secret holding DATABASE_URL"
  value       = aws_secretsmanager_secret.database.name
}

output "api_keys_secret_arn" {
  description = "ARN of the secret holding DEEPSEEK_API_KEY"
  value       = aws_secretsmanager_secret.api_keys.arn
}

output "api_keys_secret_name" {
  description = "Name of the secret holding DEEPSEEK_API_KEY"
  value       = aws_secretsmanager_secret.api_keys.name
}

output "slack_webhook_secret_arn" {
  description = "ARN of the secret holding SLACK_WEBHOOK_URL"
  value       = aws_secretsmanager_secret.slack_webhook.arn
}

output "slack_webhook_secret_name" {
  description = "Name of the secret holding SLACK_WEBHOOK_URL"
  value       = aws_secretsmanager_secret.slack_webhook.name
}
