variable "project_name" {
  description = "Short project name used as the prefix for every log group, alarm and tag"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "Log group and alarm names allow only letters, digits, hyphens, underscores and slashes, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of every log group, alarm and tag"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of every name here, so it must match the same pattern as project_name."
  }
}

variable "retention_in_days" {
  description = "How long CloudWatch keeps container logs; 0 keeps them forever"
  type        = number
  default     = 30

  validation {
    condition     = contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.retention_in_days)
    error_message = "retention_in_days must be 0 or one of the values CloudWatch accepts."
  }
}

variable "sns_topic_arn" {
  description = "Topic every alarm publishes to"
  type        = string
}

variable "ecs_cluster_name" {
  description = "Cluster CloudWatch reads the ECS metrics from"
  type        = string
}

variable "ecs_service_names" {
  description = "Services to alarm on; one CPU and one memory alarm is created per name"
  type        = list(string)

  validation {
    condition     = length(var.ecs_service_names) > 0
    error_message = "ecs_service_names must name at least one service, otherwise no ECS alarm is created."
  }
}

variable "web_alb_arn_suffix" {
  description = "ARN suffix of the internet-facing load balancer"
  type        = string
}

variable "web_target_group_arn_suffix" {
  description = "ARN suffix of the target group the web service registers with"
  type        = string
}

variable "app_target_group_arn_suffix" {
  description = "ARN suffix of the target group the API service registers with"
  type        = string
}

variable "rds_instance_identifier" {
  description = "Instance identifier CloudWatch reads the RDS metrics from"
  type        = string
}

variable "jobs_queue_name" {
  description = "Name of the main jobs queue; leave null to skip its backlog alarm"
  type        = string
  default     = null
}

variable "jobs_queue_age_threshold_seconds" {
  description = "Age of the oldest jobs queue message, in seconds, that raises an alarm"
  type        = number
  default     = 300
}

variable "dlq_queue_name" {
  description = "Name of the dead-letter queue the jobs alarm watches"
  type        = string
}

variable "ec2_instance_id" {
  description = "Ops instance ID to alarm on; leave null to skip the EC2 alarms"
  type        = string
  default     = null
}

variable "ec2_cpu_threshold" {
  description = "Average ops EC2 CPU utilization, in percent, that raises an alarm"
  type        = number
  default     = 80
}

variable "cpu_threshold" {
  description = "Average ECS CPU utilization, in percent, that raises an alarm"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Average ECS memory utilization, in percent, that raises an alarm"
  type        = number
  default     = 80
}

variable "rds_storage_threshold_bytes" {
  description = "Free storage, in bytes, below which the RDS alarm fires"
  type        = number
  default     = 5368709120
}

variable "lambda_function_name" {
  description = "Lambda to alarm on; leave null to skip the Lambda alarms"
  type        = string
  default     = null
}
