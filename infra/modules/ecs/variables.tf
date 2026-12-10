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

variable "service_name" {
  description = "Service this task runs, appended to the project prefix; must be unique inside the cluster"
  type        = string
  default     = "app"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]*$", var.service_name))
    error_message = "ECS service names allow only letters, digits, hyphens and underscores."
  }
}

variable "repository_url" {
  description = "Registry URL the Docker CLI pushes to and ECS pulls from, without a tag"
  type        = string
}

variable "image_tag" {
  description = "Tag ECS pulls from the repository; pin it to a release tag rather than latest in production"
  type        = string
  default     = "latest"
}

variable "container_port" {
  description = "Port the container listens on; set to null for a container that serves no traffic, such as the worker"
  type        = number
  default     = 8000

  validation {
    condition     = var.container_port == null || (var.container_port >= 1 && var.container_port <= 65535)
    error_message = "container_port must be between 1 and 65535, or null when the container exposes no port."
  }
}

variable "cpu" {
  description = "Task-level CPU units; Fargate accepts 256, 512, 1024, 2048, 4096, 8192 and 16384"
  type        = number
  default     = 256

  validation {
    condition     = contains([256, 512, 1024, 2048, 4096, 8192, 16384], var.cpu)
    error_message = "Fargate task CPU must be one of 256, 512, 1024, 2048, 4096, 8192 or 16384."
  }
}

variable "memory" {
  description = "Task-level memory in MiB; must be a size Fargate allows for the chosen cpu, e.g. 512 with cpu 256 and 1024 with cpu 512"
  type        = number
  default     = 512

  validation {
    condition     = var.memory >= 512
    error_message = "Fargate tasks need at least 512 MiB of memory."
  }
}

variable "desired_count" {
  description = "Number of tasks the service keeps running"
  type        = number
  default     = 1

  validation {
    condition     = var.desired_count >= 0
    error_message = "desired_count cannot be negative; use 0 to scale the service down."
  }
}

variable "subnet_ids" {
  description = "Private app subnets the tasks run in; Fargate needs at least one"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) > 0
    error_message = "subnet_ids cannot be empty; Fargate has to place the task ENIs in a subnet."
  }
}

variable "security_group_id" {
  description = "Security group attached to the task ENIs, usually the app tier group"
  type        = string
}

variable "execution_role_arn" {
  description = "IAM role ECS uses to pull the image from ECR and write container logs to CloudWatch"
  type        = string
}

variable "task_role_arn" {
  description = "IAM role the running container assumes for S3 and SQS calls; null gives the container no AWS permissions"
  type        = string
  default     = null
}

variable "assign_public_ip" {
  description = "Give the task a public IP; keep false in private subnets, which need a NAT gateway or VPC endpoints to reach ECR"
  type        = bool
  default     = false
}

variable "cluster_arn" {
  description = "ARN of the ECS cluster the service runs in"
  type        = string
}

variable "container_environment" {
  description = "Plain environment variables passed to the container, mapping variable name to value; secrets belong in `secrets` instead"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Environment variables injected from Secrets Manager, mapping variable name to a secret ARN with an optional JSON key, e.g. DEEPSEEK_API_KEY = \"arn:...:secret:rivet-ai-dev/api-keys-AbCdEf:DEEPSEEK_API_KEY::\""
  type        = map(string)
  default     = {}
}

variable "log_group_name" {
  description = "CloudWatch log group the awslogs driver writes to"
  type        = string
}

variable "target_group_arn" {
  description = "Target group the service registers its tasks with; leave null for a service that serves no traffic, such as the worker"
  type        = string
  default     = null

  validation {
    condition     = var.target_group_arn == null || var.container_port != null
    error_message = "A target group needs a container port, so set container_port when target_group_arn is set."
  }
}
