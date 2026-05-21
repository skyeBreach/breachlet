# ==================================================================================================================== #
# Module - ECS Outputs
# ==================================================================================================================== #
# Cluster

output "cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.app.name
}

# ==================================================================================================================== #
# ECR

output "ecr_repository_url" {
  description = "ECR repository URL for the breachlet-server image"
  value       = aws_ecr_repository.app.repository_url
}