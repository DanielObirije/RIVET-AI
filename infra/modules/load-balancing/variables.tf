variable "project_name" {
  description = "Short project name used as the prefix for every resource name and tag"
  type        = string
  default     = "rivet-ai"
}

variable "environment" {
  description = "Deployment environment, used for tagging"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "VPC the target groups belong to"
  type        = string
}

variable "web_security_group_id" {
  description = "Security group that accepts public HTTP traffic"
  type        = string
}

variable "app_security_group_id" {
  description = "Security group that accepts traffic from the web tier"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the internet-facing load balancer"
  type        = list(string)
}

variable "private_app_subnet_ids" {
  description = "Private app subnets for the internal load balancer"
  type        = list(string)
}
