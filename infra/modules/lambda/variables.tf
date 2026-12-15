variable "project_name" {
  description = "Short project name used as the prefix for the function name and tags"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "Lambda function names allow only letters, digits, hyphens and underscores, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of the function name and tags"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of the function name, so it must match the same pattern as project_name."
  }
}

variable "execution_role_arn" {
  description = "ARN of the role the function assumes to read the Slack webhook secret and write logs"
  type        = string
}

variable "slack_webhook_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the Slack webhook URL"
  type        = string
}

variable "runtime" {
  description = "Python runtime for the alert notifier"
  type        = string
  default     = "python3.12"
}

variable "timeout_seconds" {
  description = "How long the function may wait on Slack before Lambda aborts the invocation"
  type        = number
  default     = 30

  validation {
    condition     = var.timeout_seconds >= 3 && var.timeout_seconds <= 900
    error_message = "timeout_seconds must be between 3 and 900, the range Lambda accepts."
  }
}
