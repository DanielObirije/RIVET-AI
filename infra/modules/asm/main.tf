locals {
  prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# the API and worker read one DATABASE_URL, so the whole connection string is
# the secret; RDS is given the same password through its master_password input
resource "aws_secretsmanager_secret" "database" {
  name        = "${local.prefix}/database"
  description = "PostgreSQL connection string used by the API and worker"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/database"
  })
}

resource "aws_secretsmanager_secret_version" "database" {
  secret_id     = aws_secretsmanager_secret.database.id
  secret_string = jsonencode({ DATABASE_URL = var.database_url })
}

resource "aws_secretsmanager_secret" "api_keys" {
  name        = "${local.prefix}/api-keys"
  description = "Third-party API credentials, read only by the worker"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/api-keys"
  })
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  secret_id     = aws_secretsmanager_secret.api_keys.id
  secret_string = jsonencode({ DEEPSEEK_API_KEY = var.deepseek_api_key })
}

resource "aws_secretsmanager_secret" "slack_webhook" {
  name        = "${local.prefix}/slack-webhook"
  description = "Slack incoming webhook URL, read only by the alerts Lambda"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/slack-webhook"
  })
}

resource "aws_secretsmanager_secret_version" "slack_webhook" {
  secret_id     = aws_secretsmanager_secret.slack_webhook.id
  secret_string = jsonencode({ SLACK_WEBHOOK_URL = var.slack_webhook_url })
}
