locals {
  identifier = "${var.project_name}-${var.environment}-postgres"

  subnet_group_name = "${var.project_name}-${var.environment}-db-subnets"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}


resource "aws_db_instance" "postgres" {
  identifier = local.identifier

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted

  db_name  = var.database_name
  username = var.master_username
  port     = var.port

  manage_master_user_password = true
  publicly_accessible         = var.publicly_accessible
  multi_az                    = var.multi_az

  db_subnet_group_name   = local.subnet_group_name
  vpc_security_group_ids = [var.db_security_group_id]

  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = "${local.identifier}-final"

  tags = merge(local.common_tags, {
    Name = local.identifier
  })
}
