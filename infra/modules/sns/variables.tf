variable "project_name" {
  description = "Short project name used as the prefix for the topic name and tags"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "SNS topic names allow only letters, digits, hyphens and underscores, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of the topic name and tags"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of the topic name, so it must match the same pattern as project_name."
  }
}

variable "lambda_function_arn" {
  description = "ARN of the Slack notifier Lambda; leave null to create the topic without a subscriber"
  type        = string
  default     = null
}

variable "lambda_function_name" {
  description = "Name of the Slack notifier Lambda, needed for the invoke permission; must be set together with lambda_function_arn"
  type        = string
  default     = null
}
