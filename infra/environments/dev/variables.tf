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

variable "deepseek_api_key" {
  description = "DeepSeek API key injected into the worker as DEEPSEEK_API_KEY"
  type        = string
  sensitive   = true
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
