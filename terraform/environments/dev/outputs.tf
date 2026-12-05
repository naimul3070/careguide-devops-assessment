output "vpc_id" {
  description = "Care Guide VPC ID"
  value       = module.network.vpc_id
}

output "ec2_instance_id" {
  description = "Care Guide EC2 instance ID"
  value       = module.compute.instance_id
}

output "ec2_public_ip" {
  description = "Care Guide EC2 public IP"
  value       = module.compute.public_ip
}

output "ecr_repository_url" {
  description = "Care Guide ECR repository URL"
  value       = module.ecr.repository_url
}

output "cloudwatch_dashboard" {
  description = "CloudWatch dashboard name"
  value       = module.monitoring.dashboard_name
}
