variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"
}

variable "environment" {
  description = "Deployment environment, part of every resource name and tag"
  type        = string
  default     = "dev"
}

variable "db_subnet_group_name" {
  description = "Existing DB subnet group the instance is placed in; it must cover the private data subnets"
  type        = string

  validation {
    condition     = length(trimspace(var.db_subnet_group_name)) > 0
    error_message = "db_subnet_group_name cannot be empty; RDS needs a subnet group that spans at least two availability zones."
  }
}

variable "db_security_group_id" {
  description = "Security group that permits PostgreSQL from the application tier"
  type        = string
}

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "Instance class for the database"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Initial storage in gigabytes"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Upper storage limit in gigabytes for storage autoscaling"
  type        = number
  default     = 100
}

variable "storage_type" {
  description = "Storage type for the database volume"
  type        = string
  default     = "gp3"
}

variable "storage_encrypted" {
  description = "Encrypt the database volume with the default KMS key"
  type        = bool
  default     = true
}

variable "database_name" {
  description = "Initial database created inside the instance; matches the database name in DATABASE_URL"
  type        = string
  default     = "rivet"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.database_name))
    error_message = "RDS database names must start with a letter and contain only letters, digits and underscores."
  }
}

variable "master_username" {
  description = "Master username for the instance; RDS does not allow hyphens here"
  type        = string
  default     = "rivet"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.master_username))
    error_message = "RDS master usernames must start with a letter and contain only letters, digits and underscores."
  }
}

variable "master_password" {
  description = "Master password; when null RDS creates and rotates one in its own Secrets Manager secret"
  type        = string
  sensitive   = true
  default     = null

  validation {
    condition     = var.master_password == null || length(var.master_password) >= 8
    error_message = "RDS master passwords must be at least 8 characters; leave the variable null to let RDS generate one."
  }
}

variable "port" {
  description = "Port the database listens on"
  type        = number
  default     = 5432
}

variable "publicly_accessible" {
  description = "Give the instance a public IP; keep false so it is only reachable inside the VPC"
  type        = bool
  default     = false
}

variable "multi_az" {
  description = "Run a standby in a second availability zone"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when the instance is destroyed, useful for throwaway environments"
  type        = bool
  default     = false
}

