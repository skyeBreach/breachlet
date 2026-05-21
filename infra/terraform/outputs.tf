# ==================================================================================================================== #
# Terraform - Outputs
#
# Root-level outputs exposed from modules.
# ==================================================================================================================== #
# ALB

output "alb_dns_name" {
  description = "DNS name of the application load balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Route 53 zone ID of the ALB (for alias records)"
  value       = module.alb.alb_zone_id
}

# ==================================================================================================================== #
# RDS

output "rds_endpoint" {
  description = "RDS instance endpoint (host:port)"
  value       = module.rds.endpoint
}

output "rds_address" {
  description = "RDS instance hostname"
  value       = module.rds.address
}

# ==================================================================================================================== #
# ECS

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs.service_name
}

output "ecr_repository_url" {
  description = "ECR repository URL for the breachlet-server image"
  value       = module.ecs.ecr_repository_url
}

# ==================================================================================================================== #
# Bastion

output "bastion_public_ip" {
  description = "Public IP of the bastion EC2 instance"
  value       = module.bastion.public_ip
}

output "bastion_public_dns" {
  description = "Public DNS name of the bastion EC2 instance"
  value       = module.bastion.public_dns
}