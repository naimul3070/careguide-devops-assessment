output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.careguide.id
}

output "public_ip" {
  description = "EC2 public IP address"
  value       = aws_instance.careguide.public_ip
}

output "private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.careguide.private_ip
}
