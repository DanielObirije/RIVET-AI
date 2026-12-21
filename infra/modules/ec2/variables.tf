variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.project_name))
    error_message = "project_name must contain only letters, digits, hyphens and underscores."
  }
}

variable "environment" {
  description = "Deployment environment, part of every resource name and tag"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.environment))
    error_message = "environment must contain only letters, digits, hyphens and underscores."
  }
}

variable "ops_subnet_id" {
  description = "Private ops subnet the instance runs in"
  type        = string
}

variable "ops_security_group_id" {
  description = "Security group allowing OTLP from the app tier and admin access"
  type        = string
}

variable "iam_instance_profile_name" {
  description = "Instance profile granting SSM and Secrets Manager access"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the ops services"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Size of the root volume in gigabytes"
  type        = number
  default     = 30
}

variable "data_volume_size" {
  description = "Size of the persistent data volume in gigabytes"
  type        = number
  default     = 20
}

variable "grafana_otlp_endpoint" {
  description = "Grafana Cloud OTLP endpoint the Collector exports traces and metrics to"
  type        = string

  validation {
    condition     = can(regex("^https://[^[:space:]]+$", var.grafana_otlp_endpoint))
    error_message = "grafana_otlp_endpoint must be an https:// URL."
  }
}

variable "cloudflare_tunnel_secret_arn" {
  description = "ARN of the Secrets Manager secret holding CLOUDFLARE_TUNNEL_TOKEN"
  type        = string
}

variable "grafana_otlp_auth_secret_arn" {
  description = "ARN of the Secrets Manager secret holding GRAFANA_OTLP_AUTH"
  type        = string
}

variable "database_secret_arn" {
  description = "ARN of the Secrets Manager secret holding DATABASE_URL, used to provision the Flagsmith database"
  type        = string
}

variable "flagsmith_secret_arn" {
  description = "ARN of the Secrets Manager secret holding generated Flagsmith credentials"
  type        = string
}
