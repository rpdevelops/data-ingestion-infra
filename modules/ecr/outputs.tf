output "api_repository_url" {
  description = "ECR repository URL for API"
  value       = aws_ecr_repository.api.repository_url
}

output "worker_repository_url" {
  description = "ECR repository URL for Worker"
  value       = aws_ecr_repository.worker.repository_url
}

output "frontend_repository_url" {
  description = "ECR repository URL for Frontend"
  value       = aws_ecr_repository.frontend.repository_url
}

output "api_repository_arn" {
  description = "ECR repository ARN for API"
  value       = aws_ecr_repository.api.arn
}

output "worker_repository_arn" {
  description = "ECR repository ARN for Worker"
  value       = aws_ecr_repository.worker.arn
}

output "frontend_repository_arn" {
  description = "ECR repository ARN for Frontend"
  value       = aws_ecr_repository.frontend.arn
}
