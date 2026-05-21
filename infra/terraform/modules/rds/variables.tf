# ==================================================================================================================== #
# Module - RDS Variables
# ==================================================================================================================== #
# Naming

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
}

# ==================================================================================================================== #
# Network

variable "private_subnet_ids" {
  description = "Private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs for the RDS instance"
  type        = list(string)
}

# ==================================================================================================================== #
# Database

variable "db_name" {
  description = "RDS database name"
  type        = string
}

variable "username" {
  description = "RDS master username"
  type        = string
}

variable "password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}