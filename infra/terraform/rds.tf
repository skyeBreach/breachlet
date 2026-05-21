# ==================================================================================================================== #
# Terraform - RDS PostgreSQL
#
# Single-AZ PostgreSQL 17 instance on db.t4g.micro. Uses a custom parameter
# group to enable the pg_cron extension. No public access; only reachable from
# the ECS security group on port 5432.
# ==================================================================================================================== #
# Subnet Group

resource "aws_db_subnet_group" "main" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${local.name_prefix}-db-subnet-group"
  }
}

# ==================================================================================================================== #
# Parameter Group

resource "aws_db_parameter_group" "main" {
  name   = "${local.name_prefix}-pg17-params"
  family = "postgres17"

  parameter {
    name  = "shared_preload_libraries"
    value = "pg_cron"
  }

  parameter {
    name  = "cron.database_name"
    value = var.db_name
  }

  tags = {
    Name = "${local.name_prefix}-pg17-params"
  }
}

# ==================================================================================================================== #
# RDS Instance

resource "aws_db_instance" "rds" {
  identifier = "${local.name_prefix}-db"

  engine               = "postgres"
  engine_version       = "17"
  instance_class       = var.db_instance_class
  allocated_storage    = 20
  storage_type         = "gp3"
  max_allocated_storage = 100

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name    = aws_db_parameter_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]

  multi_az               = false
  publicly_accessible    = false
  skip_final_snapshot    = false
  final_snapshot_identifier = "${local.name_prefix}-final-snapshot"

  backup_retention_period = 7
  deletion_protection     = false

  tags = {
    Name = "${local.name_prefix}-db"
  }
}