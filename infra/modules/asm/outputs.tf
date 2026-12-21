output "database_secret_arn" {
  description = "ARN of the secret holding DATABASE_URL"
  value       = aws_secretsmanager_secret.database.arn
}

output "database_secret_name" {
  description = "Name of the secret holding DATABASE_URL"
  value       = aws_secretsmanager_secret.database.name
}

output "api_keys_secret_arn" {
  description = "ARN of the secret holding DEEPSEEK_API_KEY and LANGSMITH_API_KEY"
  value       = aws_secretsmanager_secret.api_keys.arn
}

output "api_keys_secret_name" {
  description = "Name of the secret holding DEEPSEEK_API_KEY and LANGSMITH_API_KEY"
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

output "cloudflare_tunnel_secret_arn" {
  description = "ARN of the secret holding CLOUDFLARE_TUNNEL_TOKEN"
  value       = aws_secretsmanager_secret.cloudflare_tunnel.arn
}

output "cloudflare_tunnel_secret_name" {
  description = "Name of the secret holding CLOUDFLARE_TUNNEL_TOKEN"
  value       = aws_secretsmanager_secret.cloudflare_tunnel.name
}

output "grafana_otlp_auth_secret_arn" {
  description = "ARN of the secret holding GRAFANA_OTLP_AUTH"
  value       = aws_secretsmanager_secret.grafana_otlp_auth.arn
}

output "grafana_otlp_auth_secret_name" {
  description = "Name of the secret holding GRAFANA_OTLP_AUTH"
  value       = aws_secretsmanager_secret.grafana_otlp_auth.name
}

output "flagsmith_secret_arn" {
  description = "ARN of the secret holding Flagsmith runtime credentials"
  value       = aws_secretsmanager_secret.flagsmith.arn
}

output "flagsmith_secret_name" {
  description = "Name of the secret holding Flagsmith runtime credentials"
  value       = aws_secretsmanager_secret.flagsmith.name
}
