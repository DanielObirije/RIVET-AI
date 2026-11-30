output "repository_name" {
  description = "Name of the ECR repository"
  value       = aws_ecr_repository.main.name
}

output "repository_url" {
  description = "Registry URL the Docker CLI pushes to and ECS pulls from, without a tag"
  value       = aws_ecr_repository.main.repository_url
}

output "repository_arn" {
  description = "ARN of the ECR repository, used in IAM pull policies"
  value       = aws_ecr_repository.main.arn
}
