variable "project_name" {
  description = "Short project name used as the prefix for every secret name and tag"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "Secret names allow only letters, digits and the characters /_+=.@- so project_name must stay within that."
  }
}

variable "environment" {
  description = "Deployment environment, part of every secret name and tag"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of every secret name, so it must match the same pattern as project_name."
  }
}

variable "database_url" {
  description = "Full PostgreSQL connection string, including the password, injected into the API and worker as DATABASE_URL"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^postgres(ql)?://[^[:space:]]+$", var.database_url))
    error_message = "database_url must be a postgresql:// or postgres:// URL without spaces."
  }
}

variable "deepseek_api_key" {
  description = "DeepSeek API key injected into the worker as DEEPSEEK_API_KEY"
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.deepseek_api_key)) > 0
    error_message = "deepseek_api_key cannot be empty; the worker cannot answer a message without it."
  }
}

variable "langsmith_api_key" {
  description = "LangSmith API key injected into the worker as LANGSMITH_API_KEY"
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.langsmith_api_key)) > 0
    error_message = "langsmith_api_key cannot be empty when LangSmith tracing is enabled."
  }
}

variable "slack_webhook_url" {
  description = "Slack incoming webhook URL the alerts Lambda posts to"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^https://hooks\\.slack\\.com/[^[:space:]]+$", var.slack_webhook_url))
    error_message = "slack_webhook_url must be a Slack incoming webhook URL starting with https://hooks.slack.com/."
  }
}

variable "cloudflare_tunnel_token" {
  description = "Cloudflare Tunnel token the ops instance uses to expose Jaeger and Flagsmith"
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.cloudflare_tunnel_token)) > 0
    error_message = "cloudflare_tunnel_token cannot be empty."
  }
}

variable "grafana_otlp_auth" {
  description = "Grafana Cloud OTLP credentials in instanceID:token form"
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.grafana_otlp_auth)) > 0
    error_message = "grafana_otlp_auth cannot be empty."
  }
}
