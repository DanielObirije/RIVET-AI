data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  public_subnet_cidrs = [
    var.public_subnet_1_cidr,
    var.public_subnet_2_cidr,
  ]

  private_app_subnet_cidrs = [
    var.private_app_subnet_1_cidr,
    var.private_app_subnet_2_cidr,
  ]

  private_data_subnet_cidrs = [
    var.private_data_subnet_1_cidr,
    var.private_data_subnet_2_cidr,
  ]

  private_ops_subnet_cidrs = [
    var.private_ops_subnet_1_cidr,
  ]

  private_subnet_cidrs = concat(
    local.private_app_subnet_cidrs,
    local.private_data_subnet_cidrs,
    local.private_ops_subnet_cidrs,
  )

  private_subnet_names = concat(
    [for i, _ in local.private_app_subnet_cidrs : "app-${i + 1}"],
    [for i, _ in local.private_data_subnet_cidrs : "data-${i + 1}"],
    [for i, _ in local.private_ops_subnet_cidrs : "ops-${i + 1}"],
  )

  # private subnets are ordered app, data, ops in aws_subnet.private_subnets
  private_data_start = length(local.private_app_subnet_cidrs)
  private_ops_start  = local.private_data_start + length(local.private_data_subnet_cidrs)

  private_data_subnet_ids = slice(
    aws_subnet.private_subnets[*].id,
    local.private_data_start,
    local.private_ops_start,
  )

  private_ops_subnet_ids = slice(
    aws_subnet.private_subnets[*].id,
    local.private_ops_start,
    local.private_ops_start + length(local.private_ops_subnet_cidrs),
  )

  ops_admin_ports = {
    jaeger    = 16686
    flagsmith = 8000
  }

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
