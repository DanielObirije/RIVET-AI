variable "aws_region" {
  description = "Region the dev environment is deployed to"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH into the web tier"
  type        = string
  default     = "0.0.0.0/0"
}

variable "retention_in_days" {
  description = "How long CloudWatch keeps container logs; 0 keeps them forever"
  type        = number
  default     = 30
}

variable "image_tag" {
  description = "Release tag to deploy; each service pushes its own prefixed tag, because one repository holds all three images"
  type        = string
  default     = "latest"
}

variable "max_upload_size_mb" {
  description = "Largest attachment the browser, API and worker accept, in megabytes"
  type        = number
  default     = 1
}

variable "db_password" {
  description = "Master password for the RDS instance; DATABASE_URL is built from it and stored in Secrets Manager"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8
    error_message = "RDS master passwords must be at least 8 characters."
  }
}

variable "warp_source_cidrs" {
  description = "CIDR blocks allowed to reach the ops admin UIs directly, such as Cloudflare WARP ranges; leave empty to rely on the tunnel"
  type        = list(string)
  default     = []
}

variable "ops_instance_type" {
  description = "EC2 instance type for the ops instance"
  type        = string
  default     = "t3.small"
}

variable "ops_data_volume_size" {
  description = "Size of the persistent ops data volume in gigabytes"
  type        = number
  default     = 20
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
  description = "LangSmith API key injected into the worker as LANGCHAIN_API_KEY"
  type        = string
  sensitive   = true

  validation {
    condition     = length(trimspace(var.langsmith_api_key)) > 0
    error_message = "langsmith_api_key cannot be empty."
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

variable "grafana_otlp_endpoint" {
  description = "Grafana Cloud OTLP endpoint, for example https://otlp-gateway-prod-us-central-0.grafana.net/otlp"
  type        = string

  validation {
    condition     = can(regex("^https://[^[:space:]]+$", var.grafana_otlp_endpoint))
    error_message = "grafana_otlp_endpoint must be an https:// URL without spaces."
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

variable "slack_webhook_url" {
  description = "Slack incoming webhook URL the alerts Lambda posts to"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^https://hooks\\.slack\\.com/[^[:space:]]+$", var.slack_webhook_url))
    error_message = "slack_webhook_url must be a Slack incoming webhook URL starting with https://hooks.slack.com/."
  }
}
