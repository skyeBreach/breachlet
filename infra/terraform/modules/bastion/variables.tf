# ==================================================================================================================== #
# Module - Bastion Variables
# ==================================================================================================================== #
# Naming

variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
}

# ==================================================================================================================== #
# Network

variable "public_subnet_id" {
  description = "Public subnet ID for the bastion instance"
  type        = string
}

variable "bastion_sg_id" {
  description = "Security group ID for the bastion"
  type        = string
}

# ==================================================================================================================== #
# Compute

variable "instance_type" {
  description = "EC2 instance type for the bastion host"
  type        = string
  default     = "t4g.micro"
}

# ==================================================================================================================== #
# Access

variable "ssh_public_key" {
  description = "SSH public key for bastion host access"
  type        = string
  sensitive   = true
}