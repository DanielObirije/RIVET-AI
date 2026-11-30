variable "project_name" {
  description = "Short project name used as the prefix for the repository name and tags"
  type        = string
  default     = "rivet-ai"

  validation {
    condition     = can(regex("^[a-z0-9]+([._-][a-z0-9]+)*$", var.project_name))
    error_message = "ECR repository names allow only lowercase letters, digits and single '.', '_' or '-' separators, so project_name must match that."
  }
}

variable "environment" {
  description = "Deployment environment, part of the repository name and tags"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9]+([._-][a-z0-9]+)*$", var.environment))
    error_message = "environment is part of the repository name, so it must match the ECR name pattern: lowercase letters, digits and single separators."
  }
}

variable "image_tag_mutability" {
  description = "Whether an existing image tag can be overwritten. IMMUTABLE fails the push instead of silently replacing the image a deployment points at"
  type        = string
  default     = "MUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "scan_on_push" {
  description = "Run the basic vulnerability scan on every image pushed to the repository"
  type        = bool
  default     = true
}

variable "retained_image_count" {
  description = "Maximum number of images, tagged or untagged, kept before the lifecycle policy expires the oldest"
  type        = number
  default     = 10

  validation {
    condition     = var.retained_image_count >= 1
    error_message = "retained_image_count must be at least 1, otherwise the newest image is expired as soon as it is pushed."
  }
}

variable "untagged_image_retention_days" {
  description = "Age in days after which an untagged image is expired"
  type        = number
  default     = 14

  validation {
    condition     = var.untagged_image_retention_days >= 1
    error_message = "untagged_image_retention_days must be at least 1."
  }
}
