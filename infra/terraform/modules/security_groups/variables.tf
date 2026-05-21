# ==================================================================================================================== #
# Module - Security Groups Variables
# ==================================================================================================================== #
# Naming

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
}

# ==================================================================================================================== #
# Network

variable "vpc_id" {
  description = "VPC ID to attach security groups to"
  type        = string
}

# ==================================================================================================================== #
# Bastion

variable "bastion_ssh_cidrs" {
  description = "CIDR blocks allowed SSH access to the bastion"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}