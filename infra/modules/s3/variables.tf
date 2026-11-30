variable "project_name" {
  description = "Short project name used as the prefix for the bucket name and tags"
  type        = string
  default     = "rivet-ai"
}

variable "environment" {
  description = "Deployment environment, part of the bucket name and tags"
  type        = string
  default     = "dev"
}
