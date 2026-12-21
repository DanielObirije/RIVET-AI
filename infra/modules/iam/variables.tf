variable "project_name" {
  description = "Short project name used as the prefix for the execution role name and tags"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "IAM role names allow only letters, digits and the characters +=,.@-_ so project_name must stay within that."
  }
}

variable "environment" {
  description = "Deployment environment, part of the execution role name and tags"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of the execution role name, so it must match the same pattern as project_name."
  }
}

variable "s3_bucket_arn" {
  description = "ARN of the attachments bucket the task role reads and writes"
  type        = string
}

variable "sqs_queue_arn" {
  description = "ARN of the job queue the task role sends to and consumes from"
  type        = string
}

variable "secret_arns" {
  description = "Secrets Manager ARNs ECS injects into the task as environment variables; the execution role reads them at container start"
  type        = list(string)
  default     = []
}

variable "slack_webhook_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the Slack webhook URL that the alerts Lambda reads"
  type        = string
}

variable "ops_read_secret_arns" {
  description = "Secrets Manager ARNs the ops instance reads at boot, such as the database URL, Cloudflare token and Grafana OTLP credentials"
  type        = list(string)
  default     = []
}

variable "ops_write_secret_arns" {
  description = "Secrets Manager ARNs the ops instance may update, used to persist generated Flagsmith credentials across replacement"
  type        = list(string)
  default     = []
}