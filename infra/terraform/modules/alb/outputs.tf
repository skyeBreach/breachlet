# ==================================================================================================================== #
# Module - ALB Outputs
# ==================================================================================================================== #
# Access

output "alb_dns_name" {
  description = "DNS name of the application load balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Route 53 zone ID of the ALB (for alias records)"
  value       = aws_lb.main.zone_id
}

# ==================================================================================================================== #
# Routing

output "target_group_arn" {
  description = "ARN of the target group (used by ECS service)"
  value       = aws_lb_target_group.app.arn
}

output "http_listener_arn" {
  description = "ARN of the HTTP listener (used as ECS service dependency)"
  value       = aws_lb_listener.http.arn
}