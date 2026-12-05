output "repository_url" {
  description = "ECR repository URL"
  value       = aws_ecr_repository.careguide.repository_url
}

output "repository_arn" {
  description = "ECR repository ARN"
  value       = aws_ecr_repository.careguide.arn
}
