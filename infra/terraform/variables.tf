# ==================================================================================================================== #
# Terraform - Variables
#
# Input variables for the pre-production deployment.
# ==================================================================================================================== #
# Region

variable "region" {
  description = "AWS region for all resources"
  type        = string
  default     = "eu-west-2"
}

# ==================================================================================================================== #
# Environment

variable "environment" {
  description = "Deployment environment name, used as a resource prefix"
  type        = string
  default     = "preprod"
}

# ==================================================================================================================== #
# Database

variable "db_name" {
  description = "RDS database name"
  type        = string
  default     = "breachlet"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_max_connections" {
  description = "Maximum database connections in the app pool"
  type        = number
  default     = 20
}

variable "db_min_connections" {
  description = "Minimum database connections in the app pool"
  type        = number
  default     = 5
}

# ==================================================================================================================== #
# ECS

variable "ecs_cpu" {
  description = "CPU units for the ECS task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "ecs_memory" {
  description = "Memory in MiB for the ECS task"
  type        = number
  default     = 512
}