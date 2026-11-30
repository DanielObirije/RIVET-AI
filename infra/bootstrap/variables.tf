variable "aws_region" {
  description = "Region that holds the Terraform state bucket"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project name used for tagging"
  type        = string
  default     = "rivet-ai"
}

variable "state_bucket_name" {
  description = "Globally unique name for the Terraform remote state bucket, change it if this one is taken"
  type        = string
  default     = "rivet-ai-terraform-state"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "S3 bucket names must be 3 to 63 characters of lowercase letters, digits, dots and hyphens, starting and ending with a letter or digit."
  }
}
