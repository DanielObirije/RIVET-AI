variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "ECS cluster, service and task family names allow only letters, digits, hyphens and underscores, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of every resource name and tag"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment is part of every ECS resource name, so it must match the same pattern as project_name."
  }
}

variable "container_insights_enabled" {
  description = "Publish ECS Container Insights metrics; required for MemoryUtilization, which the memory alarms read"
  type        = bool
  default     = true
}