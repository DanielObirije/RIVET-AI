output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets, one per availability zone"
  value       = aws_subnet.public_subnets[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private app, data and ops subnets"
  value       = aws_subnet.private_subnets[*].id
}

output "private_ops_subnet_ids" {
  description = "IDs of the private ops subnets the observability instance runs in"
  value       = local.private_ops_subnet_ids
}

output "private_app_subnet_ids" {
  description = "IDs of the private app subnets, one per availability zone"
  value       = slice(aws_subnet.private_subnets[*].id, 0, length(local.private_app_subnet_cidrs))
}

output "private_data_subnet_ids" {
  description = "IDs of the private data subnets used by the database subnet group"
  value       = local.private_data_subnet_ids
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group RDS places the instance in"
  value       = aws_db_subnet_group.main.name
}

output "web_security_group_id" {
  description = "Security group for the internet-facing web tier"
  value       = aws_security_group.web.id
}

output "app_security_group_id" {
  description = "Security group for the application tier"
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "Security group for the database tier"
  value       = aws_security_group.db.id
}

output "ops_security_group_id" {
  description = "Security group for the private ops instance"
  value       = aws_security_group.ops.id
}
