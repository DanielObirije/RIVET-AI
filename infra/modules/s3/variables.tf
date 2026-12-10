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

variable "cors_allowed_origins" {
  description = "Origins allowed to upload and download attachments straight from the browser, e.g. http://rivet-ai-dev-web-alb-1234.us-east-1.elb.amazonaws.com"
  type        = list(string)

  validation {
    condition     = length(var.cors_allowed_origins) > 0 && alltrue([for origin in var.cors_allowed_origins : origin != ""])
    error_message = "cors_allowed_origins needs at least one non-empty origin, or the browser presigned PUT fails preflight."
  }
}
