# ==================================================================================================================== #
# Module - ALB Variables
# ==================================================================================================================== #
# Naming

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
}

# ==================================================================================================================== #
# Network

variable "vpc_id" {
  description = "VPC ID for the target group"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID for the ALB"
  type        = string
}

# ==================================================================================================================== #
# Application

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 3000
}