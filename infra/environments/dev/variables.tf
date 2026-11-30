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
