# ==================================================================================================================== #
# Terraform - Outputs
#
# Useful values emitted after apply. Use these to connect to the database
# or reach the application.
# ==================================================================================================================== #
# ALB

output "alb_dns_name" {
  description = "DNS name of the application load balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Route 53 zone ID of the ALB (for alias records)"
  value       = aws_lb.main.zone_id
}

# ==================================================================================================================== #
# RDS

output "rds_endpoint" {
  description = "RDS instance endpoint (host:port)"
  value       = aws_db_instance.rds.endpoint
}

output "rds_address" {
  description = "RDS instance hostname"
  value       = aws_db_instance.rds.address
}

# ==================================================================================================================== #
# ECR

output "ecr_repository_url" {
  description = "ECR repository URL for the breachlet-server image"
  value       = aws_ecr_repository.app.repository_url
}

# ==================================================================================================================== #
# ECS

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.app.name
}

# ==================================================================================================================== #
# Bastion

output "bastion_public_ip" {
  description = "Public IP of the bastion EC2 instance"
  value       = aws_instance.bastion.public_ip
}

output "bastion_public_dns" {
  description = "Public DNS name of the bastion EC2 instance"
  value       = aws_instance.bastion.public_dns
}