# ==================================================================================================================== #
# Module - RDS PostgreSQL
#
# Single-AZ PostgreSQL 17 instance. Uses a custom parameter group to enable
# pg_cron. No public access; only reachable from allowed security groups.
# ==================================================================================================================== #
# Subnet Group

resource "aws_db_subnet_group" "main" {
  name       = "${var.name_prefix}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.name_prefix}-db-subnet-group"
  }
}

# ==================================================================================================================== #
# Parameter Group

resource "aws_db_parameter_group" "main" {
  name   = "${var.name_prefix}-pg17-params"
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
    Name = "${var.name_prefix}-pg17-params"
  }
}

# ==================================================================================================================== #
# RDS Instance

resource "aws_db_instance" "main" {
  identifier = "${var.name_prefix}-db"

  engine               = "postgres"
  engine_version       = "17"
  instance_class       = var.instance_class
  allocated_storage    = 20
  storage_type         = "gp3"
  max_allocated_storage = 100

  db_name  = var.db_name
  username = var.username
  password = var.password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name    = aws_db_parameter_group.main.name
  vpc_security_group_ids  = var.security_group_ids

  multi_az               = false
  publicly_accessible    = false
  skip_final_snapshot    = false
  final_snapshot_identifier = "${var.name_prefix}-final-snapshot"

  backup_retention_period = 7
  deletion_protection     = false

  tags = {
    Name = "${var.name_prefix}-db"
  }
}