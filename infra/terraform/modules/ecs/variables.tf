# ==================================================================================================================== #
# Module - ECS Variables
# ==================================================================================================================== #
# Naming

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
}

# ==================================================================================================================== #
# Network

variable "private_subnet_ids" {
  description = "Private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "ecs_sg_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}

# ==================================================================================================================== #
# Compute

variable "cpu" {
  description = "CPU units for the ECS task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory in MiB for the ECS task"
  type        = number
  default     = 512
}

variable "region" {
  description = "AWS region for CloudWatch log group"
  type        = string
}

# ==================================================================================================================== #
# Database

variable "db_address" {
  description = "RDS instance hostname"
  type        = string
}

variable "db_name" {
  description = "RDS database name"
  type        = string
}

variable "db_username" {
  description = "RDS master username"
  type        = string
}

variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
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
# Load Balancer

variable "target_group_arn" {
  description = "ARN of the ALB target group"
  type        = string
}

variable "http_listener_arn" {
  description = "ARN of the ALB HTTP listener (dependency)"
  type        = string
}