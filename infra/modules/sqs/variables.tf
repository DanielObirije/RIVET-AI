variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "Queue names allow only letters, digits, hyphens and underscores, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of every resource name and tag"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of every queue name, so it must match the same pattern as project_name."
  }
}

variable "visibility_timeout_seconds" {
  description = "How long a received job message stays invisible to other workers; must exceed the worker's model timeout or the job is redelivered while still running"
  type        = number
  default     = 120

  validation {
    condition     = var.visibility_timeout_seconds >= 0 && var.visibility_timeout_seconds <= 43200
    error_message = "visibility_timeout_seconds must be between 0 and 43200 (12 hours), the range SQS accepts."
  }
}

variable "message_retention_seconds" {
  description = "How long an unconsumed job message stays on the jobs queue before SQS drops it"
  type        = number
  default     = 345600

  validation {
    condition     = var.message_retention_seconds >= 60 && var.message_retention_seconds <= 1209600
    error_message = "message_retention_seconds must be between 60 seconds and 1209600 seconds (14 days), the range SQS accepts."
  }
}

variable "dlq_message_retention_seconds" {
  description = "How long a failed job message stays on the dead-letter queue; 14 days leaves time to inspect and replay it"
  type        = number
  default     = 1209600

  validation {
    condition     = var.dlq_message_retention_seconds >= 60 && var.dlq_message_retention_seconds <= 1209600
    error_message = "dlq_message_retention_seconds must be between 60 seconds and 1209600 seconds (14 days), the range SQS accepts."
  }
}

variable "receive_wait_time_seconds" {
  description = "Long-poll duration for both queues; 20 is the SQS maximum and turns an idle poll into one request per 20 seconds"
  type        = number
  default     = 20

  validation {
    condition     = var.receive_wait_time_seconds >= 0 && var.receive_wait_time_seconds <= 20
    error_message = "receive_wait_time_seconds must be between 0 and 20, the range SQS accepts."
  }
}

variable "max_receive_count" {
  description = "Deliveries of one message before SQS moves it to the dead-letter queue"
  type        = number
  default     = 3

  validation {
    condition     = var.max_receive_count >= 1 && var.max_receive_count <= 1000
    error_message = "max_receive_count must be at least 1, or a failing message never reaches the dead-letter queue."
  }
}
