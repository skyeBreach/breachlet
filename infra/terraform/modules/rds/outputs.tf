# ==================================================================================================================== #
# Module - RDS Outputs
# ==================================================================================================================== #
# Connectivity

output "endpoint" {
  description = "RDS instance endpoint (host:port)"
  value       = aws_db_instance.main.endpoint
}

output "address" {
  description = "RDS instance hostname"
  value       = aws_db_instance.main.address
}