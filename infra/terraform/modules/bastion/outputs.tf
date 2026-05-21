# ==================================================================================================================== #
# Module - Bastion Outputs
# ==================================================================================================================== #
# Access

output "public_ip" {
  description = "Public IP of the bastion EC2 instance"
  value       = aws_instance.bastion.public_ip
}

output "public_dns" {
  description = "Public DNS name of the bastion EC2 instance"
  value       = aws_instance.bastion.public_dns
}