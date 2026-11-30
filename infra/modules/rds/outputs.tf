output "instance_identifier" {
  description = "Identifier of the PostgreSQL instance"
  value       = aws_db_instance.postgres.identifier
}

output "instance_arn" {
  description = "ARN of the PostgreSQL instance"
  value       = aws_db_instance.postgres.arn
}

output "instance_address" {
  description = "Hostname of the PostgreSQL instance, without the port"
  value       = aws_db_instance.postgres.address
}

output "instance_endpoint" {
  description = "Host and port of the PostgreSQL instance"
  value       = aws_db_instance.postgres.endpoint
}

output "instance_port" {
  description = "Port the PostgreSQL instance listens on"
  value       = aws_db_instance.postgres.port
}

output "database_name" {
  description = "Initial database created inside the instance"
  value       = aws_db_instance.postgres.db_name
}

output "master_username" {
  description = "Master username for the instance"
  value       = aws_db_instance.postgres.username
}

output "master_user_secret_arn" {
  description = "Secrets Manager secret holding the master password managed by RDS"
  value       = aws_db_instance.postgres.master_user_secret[0].secret_arn
}

output "subnet_group_name" {
  description = "Name of the DB subnet group the instance runs in"
  value       = aws_db_subnet_group.postgres.name
}

output "security_group_id" {
  description = "Security group attached to the instance"
  value       = var.db_security_group_id
}
