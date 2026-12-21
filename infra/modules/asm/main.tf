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
  description = "Third-party API credentials read only by the worker"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/api-keys"
  })
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  secret_id = aws_secretsmanager_secret.api_keys.id
  secret_string = jsonencode({
    DEEPSEEK_API_KEY  = var.deepseek_api_key
    LANGSMITH_API_KEY = var.langsmith_api_key
  })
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

resource "aws_secretsmanager_secret" "cloudflare_tunnel" {
  name        = "${local.prefix}/cloudflare-tunnel"
  description = "Cloudflare Tunnel token used by the ops instance for Jaeger and Flagsmith"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/cloudflare-tunnel"
  })
}

resource "aws_secretsmanager_secret_version" "cloudflare_tunnel" {
  secret_id     = aws_secretsmanager_secret.cloudflare_tunnel.id
  secret_string = jsonencode({ CLOUDFLARE_TUNNEL_TOKEN = var.cloudflare_tunnel_token })
}

resource "aws_secretsmanager_secret" "grafana_otlp_auth" {
  name        = "${local.prefix}/grafana-otlp-auth"
  description = "Grafana Cloud OTLP credentials in instanceID:token form, used by the ops Collector"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/grafana-otlp-auth"
  })
}

resource "aws_secretsmanager_secret_version" "grafana_otlp_auth" {
  secret_id     = aws_secretsmanager_secret.grafana_otlp_auth.id
  secret_string = jsonencode({ GRAFANA_OTLP_AUTH = var.grafana_otlp_auth })
}

# no version here: the ops instance generates the credentials on first boot and
# writes them back, so a replacement instance reuses the same Flagsmith state
resource "aws_secretsmanager_secret" "flagsmith" {
  name        = "${local.prefix}/flagsmith"
  description = "Flagsmith database password and Django secret key, persisted across ops instance replacement"

  tags = merge(local.common_tags, {
    Name = "${local.prefix}/flagsmith"
  })
}
