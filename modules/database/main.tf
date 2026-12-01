locals {
  db_identifier = "${var.project_name}-${var.environment}-db"
  tags          = merge({ Project = var.project_name, Environment = var.environment, ManagedBy = "Terraform" }, var.tags)
}

resource "aws_db_subnet_group" "main" {
  name       = "${local.db_identifier}-subnets"
  subnet_ids = var.database_subnet_ids

  tags = merge(local.tags, { Name = "${local.db_identifier}-subnets" })
}

resource "aws_db_parameter_group" "main" {
  name   = "${local.db_identifier}-params"
  family = "mysql8.0"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  tags = merge(local.tags, { Name = "${local.db_identifier}-params" })
}

resource "aws_db_instance" "main" {
  identifier = local.db_identifier

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.db_instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name   = aws_db_parameter_group.main.name
  vpc_security_group_ids = [var.database_security_group_id]

  publicly_accessible = false
  multi_az            = var.multi_az

  backup_retention_period    = var.backup_retention_period
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  apply_immediately          = true

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = merge(local.tags, { Name = local.db_identifier })
}
