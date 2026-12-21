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

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "CIDR block for public subnet 1"
  type        = string
  default     = "10.0.0.0/24"
}

variable "public_subnet_2_cidr" {
  description = "CIDR block for public subnet 2"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_app_subnet_1_cidr" {
  description = "CIDR block for private app subnet 1"
  type        = string
  default     = "10.0.10.0/24"
}

variable "private_app_subnet_2_cidr" {
  description = "CIDR block for private app subnet 2"
  type        = string
  default     = "10.0.11.0/24"
}

variable "private_data_subnet_1_cidr" {
  description = "CIDR block for private data subnet 1"
  type        = string
  default     = "10.0.20.0/24"
}

variable "private_data_subnet_2_cidr" {
  description = "CIDR block for private data subnet 2"
  type        = string
  default     = "10.0.21.0/24"
}

variable "private_ops_subnet_1_cidr" {
  description = "CIDR block for the private ops subnet"
  type        = string
  default     = "10.0.30.0/24"
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH into the web tier"
  type        = string
  default     = "0.0.0.0/0"
}

variable "warp_source_cidrs" {
  description = "CIDR blocks allowed to reach the admin UIs directly, such as Cloudflare WARP ranges; leave empty to rely on the tunnel"
  type        = list(string)
  default     = []
}